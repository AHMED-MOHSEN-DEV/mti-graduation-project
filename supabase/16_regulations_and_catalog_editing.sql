-- =====================================================================
-- 16_regulations_and_catalog_editing.sql — اللوائح وتعديل المواد والخطط من التطبيق
--
-- 1) جدول regulations: كل لائحة ليها حدود الساعات بتاعتها (18 / 21 / 9 ومعدل 3.0)،
--    وكل برنامج تابع للائحة. max_credits() بقت بتقرا من لائحة البرنامج بدل أرقام ثابتة.
-- 2) sm_* functions لمسئول النظام بس: لوائح، برامج، مواد، خطة البرنامج، المجموعات الاختيارية.
--    كل واحدة بترجع كود (ok / كود الرفض) والتحقق كله في الداتابيز.
-- اللي لسه ثابت في الكود (مش بيتغير بتغيير اللائحة): جدول التقديرات grade_scale،
-- حد الإنذار الأكاديمي 2.0، ونسب المستويات (20/40/60/80%)، وأنواع المراحل الثلاثة.
-- =====================================================================

create table regulations (
    id                  serial primary key,
    code                text not null unique,
    name_ar             text not null,
    name_en             text,
    effective_year      int,
    max_credits_default int  not null default 18 check (max_credits_default > 0),
    max_credits_high    int  not null default 21,
    high_gpa_threshold  numeric(3,2) not null default 3.00 check (high_gpa_threshold between 0 and 4),
    max_credits_summer  int  not null default 9 check (max_credits_summer > 0),
    created_at          timestamptz not null default now(),
    check (max_credits_high >= max_credits_default)
);

alter table regulations enable row level security;
create policy "read catalog" on regulations for select to authenticated using (true);
create policy "admin manages catalog" on regulations for all to authenticated
    using (is_admin()) with check (is_admin());

insert into regulations (code, name_ar, name_en, effective_year)
values ('R2007', 'لائحة الساعات المعتمدة 2007', 'Credit hours regulation 2007', 2007);

alter table programs add column regulation_id int references regulations(id);
update programs set regulation_id = (select id from regulations where code = 'R2007');
alter table programs alter column regulation_id set not null;

-- الحد الأقصى للساعات (مادة 9): بيتقرا من لائحة برنامج الطالب
create or replace function max_credits(p_student uuid, p_semester int)
returns int language sql stable security definer set search_path = public as $$
    select case
        when (select term from semesters where id = p_semester) = 'summer' then r.max_credits_summer
        when coalesce(student_gpa(p_student), 0) >= r.high_gpa_threshold then r.max_credits_high
        else r.max_credits_default end
    from students st
    join programs p    on p.id = st.program_id
    join regulations r on r.id = p.regulation_id
    where st.id = p_student;
$$;

-- خريطة المتطلبات: صف واحد لكل مادة حتى لو المادة في أكتر من برنامج
create or replace function admin_prerequisite_map(p_program int default null)
returns table (
    course_id     int,
    code          text,
    title         text,
    credits       int,
    phase         program_phase,
    requirement   requirement_type,
    prerequisites jsonb,
    unlocks       jsonb,
    plan_year     int,
    plan_term     int
)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (is_admin() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select c.id, c.code, c.title, c.credits, pc.phase, pc.requirement,
           coalesce((select jsonb_agg(jsonb_build_object('course_id', p.id, 'code', p.code,
                                                          'title', p.title, 'min_grade', cp.min_grade)
                                      order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object('course_id', d.id, 'code', d.code, 'title', d.title)
                                      order by d.code)
                     from course_prerequisites cp join courses d on d.id = cp.course_id
                     where cp.prerequisite_id = c.id), '[]'::jsonb),
           pc.plan_year::int, pc.plan_term::int
    from courses c
    left join lateral (
        select x.* from program_courses x
        where x.course_id = c.id and (p_program is null or x.program_id = p_program)
        order by x.program_id limit 1
    ) pc on true
    where p_program is null or pc.course_id is not null
    order by pc.plan_year nulls last, pc.plan_term, pc.phase nulls last, c.code;
end;
$$;

-- ---------- اللوائح ----------
-- الأكواد: ok / not_allowed / invalid_code / invalid_name / invalid_value / code_exists / not_found
create or replace function sm_save_regulation(
    p_id int, p_code text, p_name_ar text, p_name_en text, p_year int,
    p_max_default int, p_max_high int, p_threshold numeric, p_max_summer int)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(trim(coalesce(p_code, '')));
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_system_manager() then v_result := 'not_allowed';
    elsif v_code !~ '^[A-Z0-9_-]{2,20}$' then v_result := 'invalid_code';
    elsif trim(coalesce(p_name_ar, '')) = '' then v_result := 'invalid_name';
    elsif p_max_default is null or p_max_high is null or p_max_summer is null or p_threshold is null
          or p_max_default < 1 or p_max_high < p_max_default or p_max_summer < 1
          or p_threshold < 0 or p_threshold > 4 then v_result := 'invalid_value';
    elsif exists (select 1 from regulations where code = v_code and id is distinct from p_id) then
        v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from regulations where id = p_id) then
        v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into regulations (code, name_ar, name_en, effective_year, max_credits_default,
                                     max_credits_high, high_gpa_threshold, max_credits_summer)
            values (v_code, trim(p_name_ar), nullif(trim(coalesce(p_name_en, '')), ''), p_year,
                    p_max_default, p_max_high, p_threshold, p_max_summer)
            returning id into v_id;
        else
            update regulations set code = v_code, name_ar = trim(p_name_ar),
                   name_en = nullif(trim(coalesce(p_name_en, '')), ''), effective_year = p_year,
                   max_credits_default = p_max_default, max_credits_high = p_max_high,
                   high_gpa_threshold = p_threshold, max_credits_summer = p_max_summer
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- الأكواد: ok / not_allowed / not_found / has_programs
create or replace function sm_delete_regulation(p_id int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from regulations where id = p_id) then return 'not_found'; end if;
    if exists (select 1 from programs where regulation_id = p_id) then return 'has_programs'; end if;
    delete from regulations where id = p_id;
    return 'ok';
end;
$$;

-- ---------- البرامج ----------
-- الأكواد: ok / not_allowed / invalid_code / invalid_name / invalid_value /
--          regulation_not_found / code_exists / not_found
create or replace function sm_save_program(
    p_id int, p_regulation int, p_code text, p_name_ar text, p_name_en text,
    p_total_credits int, p_max_terms int, p_min_credits int)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(trim(coalesce(p_code, '')));
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_system_manager() then v_result := 'not_allowed';
    elsif v_code !~ '^[A-Z0-9_-]{2,20}$' then v_result := 'invalid_code';
    elsif trim(coalesce(p_name_ar, '')) = '' or trim(coalesce(p_name_en, '')) = '' then v_result := 'invalid_name';
    elsif p_total_credits is null or p_total_credits < 1
          or p_max_terms is null or p_max_terms < 1
          or (p_min_credits is not null and p_min_credits < 0) then v_result := 'invalid_value';
    elsif not exists (select 1 from regulations where id = p_regulation) then v_result := 'regulation_not_found';
    elsif exists (select 1 from programs where code = v_code and id is distinct from p_id) then
        v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from programs where id = p_id) then
        v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into programs (regulation_id, code, name_ar, name_en, total_credits,
                                  max_main_terms, min_credits_per_term)
            values (p_regulation, v_code, trim(p_name_ar), trim(p_name_en), p_total_credits,
                    p_max_terms, p_min_credits)
            returning id into v_id;
        else
            update programs set regulation_id = p_regulation, code = v_code, name_ar = trim(p_name_ar),
                   name_en = trim(p_name_en), total_credits = p_total_credits,
                   max_main_terms = p_max_terms, min_credits_per_term = p_min_credits
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- الأكواد: ok / not_allowed / not_found / has_students
-- حذف البرنامج بيحذف خطته ومجموعاته الاختيارية معاه
create or replace function sm_delete_program(p_id int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from programs where id = p_id) then return 'not_found'; end if;
    if exists (select 1 from students where program_id = p_id) then return 'has_students'; end if;
    delete from programs where id = p_id;
    return 'ok';
end;
$$;

-- نسخ برنامج بخطته ومجموعاته الاختيارية (مثلًا لعمل لائحة جديدة قريبة من القديمة)
-- الأكواد: نفس sm_save_program + not_found لو البرنامج الأصلي مش موجود
create or replace function sm_duplicate_program(
    p_id int, p_regulation int, p_code text, p_name_ar text, p_name_en text)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_src    programs%rowtype;
    v_result text := 'ok';
    v_new    int;
begin
    if not is_system_manager() then
        return query select 'not_allowed', null::int; return;
    end if;
    select * into v_src from programs where id = p_id;
    if not found then
        return query select 'not_found', null::int; return;
    end if;

    select r.result, r.saved_id into v_result, v_new
    from sm_save_program(null, p_regulation, p_code, p_name_ar, p_name_en,
                         v_src.total_credits, v_src.max_main_terms, v_src.min_credits_per_term) r;
    if v_result <> 'ok' then
        return query select v_result, null::int; return;
    end if;

    insert into elective_groups (program_id, code, name, phase, min_credits)
    select v_new, code, name, phase, min_credits from elective_groups where program_id = p_id;

    insert into program_courses (program_id, course_id, phase, requirement, elective_group_id, plan_year, plan_term)
    select v_new, pc.course_id, pc.phase, pc.requirement, ng.id, pc.plan_year, pc.plan_term
    from program_courses pc
    left join elective_groups og on og.id = pc.elective_group_id
    left join elective_groups ng on ng.program_id = v_new and ng.code = og.code
    where pc.program_id = p_id;

    return query select 'ok', v_new;
end;
$$;

-- ---------- المواد ----------
-- الأكواد: ok / not_allowed / invalid_code / invalid_name / invalid_value / invalid_kind /
--          code_exists / not_found
create or replace function sm_save_course(
    p_id int, p_code text, p_title text, p_credits int, p_lecture int, p_exercise int, p_lab int,
    p_kind text, p_counts_in_gpa boolean)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(regexp_replace(trim(coalesce(p_code, '')), '\s+', ' ', 'g'));
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_system_manager() then v_result := 'not_allowed';
    elsif v_code = '' or length(v_code) > 20 then v_result := 'invalid_code';
    elsif trim(coalesce(p_title, '')) = '' then v_result := 'invalid_name';
    elsif p_credits is null or p_credits < 0 or p_credits > 20
          or coalesce(p_lecture, 0) < 0 or coalesce(p_exercise, 0) < 0 or coalesce(p_lab, 0) < 0
          then v_result := 'invalid_value';
    elsif p_kind is null or p_kind not in ('regular', 'project', 'training', 'zero_credit') then
        v_result := 'invalid_kind';
    elsif exists (select 1 from courses where code = v_code and id is distinct from p_id) then
        v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from courses where id = p_id) then
        v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into courses (code, title, credits, lecture_hours, exercise_hours, lab_hours, kind, counts_in_gpa)
            values (v_code, trim(p_title), p_credits, coalesce(p_lecture, 0), coalesce(p_exercise, 0),
                    coalesce(p_lab, 0), p_kind::course_kind, coalesce(p_counts_in_gpa, true))
            returning id into v_id;
        else
            update courses set code = v_code, title = trim(p_title), credits = p_credits,
                   lecture_hours = coalesce(p_lecture, 0), exercise_hours = coalesce(p_exercise, 0),
                   lab_hours = coalesce(p_lab, 0), kind = p_kind::course_kind,
                   counts_in_gpa = coalesce(p_counts_in_gpa, true)
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- الأكواد: ok / not_allowed / not_found / in_use
-- مادة عليها سكاشن أو درجات مبتتحذفش. حذفها بيشيلها من الخطط والمتطلبات.
create or replace function sm_delete_course(p_id int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from courses where id = p_id) then return 'not_found'; end if;
    if exists (select 1 from sections where course_id = p_id)
       or exists (select 1 from course_attempts where course_id = p_id) then
        return 'in_use';
    end if;
    delete from courses where id = p_id;
    return 'ok';
end;
$$;

-- ---------- المجموعات الاختيارية ----------
-- الأكواد: ok / not_allowed / invalid_code / invalid_name / invalid_value / invalid_phase /
--          program_not_found / code_exists / not_found
create or replace function sm_save_elective_group(
    p_id int, p_program int, p_code text, p_name text, p_phase text, p_min_credits int)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(trim(coalesce(p_code, '')));
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_system_manager() then v_result := 'not_allowed';
    elsif v_code !~ '^[A-Z0-9_-]{2,30}$' then v_result := 'invalid_code';
    elsif trim(coalesce(p_name, '')) = '' then v_result := 'invalid_name';
    elsif p_min_credits is null or p_min_credits < 0 then v_result := 'invalid_value';
    elsif p_phase is null or p_phase not in ('preparatory', 'basic', 'specialized') then v_result := 'invalid_phase';
    elsif not exists (select 1 from programs where id = p_program) then v_result := 'program_not_found';
    elsif exists (select 1 from elective_groups where program_id = p_program and code = v_code
                  and id is distinct from p_id) then v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from elective_groups where id = p_id and program_id = p_program) then
        v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into elective_groups (program_id, code, name, phase, min_credits)
            values (p_program, v_code, trim(p_name), p_phase::program_phase, p_min_credits)
            returning id into v_id;
        else
            update elective_groups set code = v_code, name = trim(p_name),
                   phase = p_phase::program_phase, min_credits = p_min_credits
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- الأكواد: ok / not_allowed / not_found / has_courses
create or replace function sm_delete_elective_group(p_id int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from elective_groups where id = p_id) then return 'not_found'; end if;
    if exists (select 1 from program_courses where elective_group_id = p_id) then return 'has_courses'; end if;
    delete from elective_groups where id = p_id;
    return 'ok';
end;
$$;

-- ---------- خطة البرنامج ----------
-- بيضيف المادة للخطة أو يعدّل مكانها لو موجودة. السنة والترم يتحددوا مع بعض أو يتسابوا فاضيين.
-- الأكواد: ok / not_allowed / not_found / invalid_phase / invalid_requirement /
--          group_required / group_not_found / invalid_slot
create or replace function sm_set_plan_course(
    p_program int, p_course int, p_phase text, p_requirement text,
    p_group int, p_year int, p_term int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from programs where id = p_program)
       or not exists (select 1 from courses where id = p_course) then return 'not_found'; end if;
    if p_phase is null or p_phase not in ('preparatory', 'basic', 'specialized') then return 'invalid_phase'; end if;
    if p_requirement is null or p_requirement not in ('compulsory', 'elective') then return 'invalid_requirement'; end if;
    if (p_year is null) <> (p_term is null)
       or (p_year is not null and (p_year not between 0 and 4 or p_term not in (1, 2))) then
        return 'invalid_slot';
    end if;
    if p_requirement = 'elective' then
        if p_group is null then return 'group_required'; end if;
        if not exists (select 1 from elective_groups where id = p_group and program_id = p_program) then
            return 'group_not_found';
        end if;
    end if;

    insert into program_courses (program_id, course_id, phase, requirement, elective_group_id, plan_year, plan_term)
    values (p_program, p_course, p_phase::program_phase, p_requirement::requirement_type,
            case when p_requirement = 'elective' then p_group end, p_year, p_term)
    on conflict (program_id, course_id) do update set
        phase = excluded.phase, requirement = excluded.requirement,
        elective_group_id = excluded.elective_group_id,
        plan_year = excluded.plan_year, plan_term = excluded.plan_term;
    return 'ok';
end;
$$;

-- الأكواد: ok / not_allowed / not_found / has_enrollments
-- مبتتشالش من الخطة لو فيه طلاب البرنامج مسجلينها في الفصل الحالي
create or replace function sm_remove_plan_course(p_program int, p_course int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from program_courses where program_id = p_program and course_id = p_course) then
        return 'not_found';
    end if;
    if exists (
        select 1 from enrollments e
        join sections s on s.id = e.section_id
        join students st on st.id = e.student_id
        where st.program_id = p_program and s.course_id = p_course
          and e.status in ('requested', 'enrolled')
    ) then return 'has_enrollments'; end if;
    delete from program_courses where program_id = p_program and course_id = p_course;
    return 'ok';
end;
$$;

-- ---------- الصلاحيات ----------
grant execute on function
    sm_save_regulation(int, text, text, text, int, int, int, numeric, int),
    sm_delete_regulation(int),
    sm_save_program(int, int, text, text, text, int, int, int),
    sm_delete_program(int),
    sm_duplicate_program(int, int, text, text, text),
    sm_save_course(int, text, text, int, int, int, int, text, boolean),
    sm_delete_course(int),
    sm_save_elective_group(int, int, text, text, text, int),
    sm_delete_elective_group(int),
    sm_set_plan_course(int, int, text, text, int, int, int),
    sm_remove_plan_course(int, int),
    admin_prerequisite_map(int)
    to authenticated;
revoke execute on function
    sm_save_regulation(int, text, text, text, int, int, int, numeric, int),
    sm_delete_regulation(int),
    sm_save_program(int, int, text, text, text, int, int, int),
    sm_delete_program(int),
    sm_duplicate_program(int, int, text, text, text),
    sm_save_course(int, text, text, int, int, int, int, text, boolean),
    sm_delete_course(int),
    sm_save_elective_group(int, int, text, text, text, int),
    sm_delete_elective_group(int),
    sm_set_plan_course(int, int, text, text, int, int, int),
    sm_remove_plan_course(int, int),
    admin_prerequisite_map(int)
    from public, anon;
