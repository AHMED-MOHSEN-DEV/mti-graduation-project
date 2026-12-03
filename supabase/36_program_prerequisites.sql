-- 36: المتطلبات السابقة لكل برنامج.
-- اللائحة بتضم أكتر من برنامج، وكل برنامج له ورقة خطته. المادة نفسها (بنفس الكود) ممكن تبقى
-- في أكتر من برنامج، وكل برنامج ممكن يحط لها متطلبات مختلفة. فالمتطلب بقى تابع لبرنامج:
--   program_id = برنامج معين  → بيتطبق على طلاب البرنامج ده بس
--   program_id = null         → مشترك لكل البرامج (من استيراد قديم من غير عمود البرنامج)
-- المتطلبات الموجودة اتوزعت على البرامج اللي المادة في خطتها.

-- ---- الجدول ----
alter table course_prerequisites
    add column if not exists program_id int references programs(id) on delete cascade;
alter table course_prerequisites drop constraint if exists course_prerequisites_pkey;
alter table course_prerequisites
    add column if not exists id bigint generated always as identity primary key;
create unique index if not exists course_prerequisites_unique
    on course_prerequisites (course_id, prerequisite_id, coalesce(program_id, 0));
create index if not exists course_prerequisites_program on course_prerequisites (program_id);

-- ---- الدائرة جوه البرنامج ----
-- المتطلبات اللي بتتطبق على برنامج: بتاعته + المشتركة. من غير برنامج: كل الصفوف (أحوط).
drop function if exists prerequisite_creates_cycle(int, int);
create or replace function prerequisite_creates_cycle(p_course int, p_prereq int, p_program int default null)
returns boolean
language sql stable security definer set search_path = public as $$
    with recursive applicable as (
        select course_id, prerequisite_id from course_prerequisites
        where p_program is null or program_id is null or program_id = p_program
    ), chain(id) as (
        select prerequisite_id from applicable where course_id = p_prereq
        union
        select r.prerequisite_id from applicable r join chain on r.course_id = chain.id
    )
    select p_course = p_prereq or exists (select 1 from chain where id = p_course);
$$;
revoke execute on function prerequisite_creates_cycle(int, int, int) from public, anon, authenticated;

create or replace function trg_prevent_prerequisite_cycle()
returns trigger
language plpgsql set search_path = public as $$
begin
    if tg_op = 'UPDATE' and new.course_id = old.course_id and new.prerequisite_id = old.prerequisite_id
       and new.program_id is not distinct from old.program_id then
        return new;
    end if;
    if prerequisite_creates_cycle(new.course_id, new.prerequisite_id, new.program_id) then
        raise exception 'cycle_detected' using errcode = 'check_violation';
    end if;
    return new;
end;
$$;

-- ---- توزيع المتطلبات الموجودة على البرامج ----
insert into course_prerequisites (course_id, prerequisite_id, min_grade, program_id)
select cp.course_id, cp.prerequisite_id, cp.min_grade, pc.program_id
from course_prerequisites cp
join program_courses pc on pc.course_id = cp.course_id
where cp.program_id is null;

delete from course_prerequisites cp
where cp.program_id is null
  and exists (select 1 from program_courses pc where pc.course_id = cp.course_id);

-- ---- دوال الأدمن ----
drop function if exists admin_add_prerequisite(int, int, text);
create or replace function admin_add_prerequisite(p_course int, p_prerequisite int,
                                                  p_min_grade text default 'D', p_program int default null)
returns text
language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if p_course = p_prerequisite then return 'same_course'; end if;
    if not exists (select 1 from courses where id = p_course)
       or not exists (select 1 from courses where id = p_prerequisite)
       or (p_program is not null and not exists (select 1 from programs where id = p_program)) then
        return 'not_found';
    end if;
    if exists (select 1 from course_prerequisites
               where course_id = p_course and prerequisite_id = p_prerequisite
                 and program_id is not distinct from p_program) then
        return 'already_exists';
    end if;
    if not _valid_pass_grade(p_min_grade) then return 'invalid_grade'; end if;
    if prerequisite_creates_cycle(p_course, p_prerequisite, p_program) then return 'cycle_detected'; end if;

    insert into course_prerequisites (course_id, prerequisite_id, min_grade, program_id)
    values (p_course, p_prerequisite, p_min_grade, p_program);
    return 'ok';
end;
$$;

-- البرنامج null = كل الصفوف بتاعة المتطلب ده. غير كده: صف البرنامج (أو المشترك).
drop function if exists admin_update_prerequisite_grade(int, int, text);
create or replace function admin_update_prerequisite_grade(p_course int, p_prerequisite int,
                                                           p_min_grade text, p_program int default null)
returns text
language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if not _valid_pass_grade(p_min_grade) then return 'invalid_grade'; end if;
    update course_prerequisites set min_grade = p_min_grade
    where course_id = p_course and prerequisite_id = p_prerequisite
      and (p_program is null or program_id is null or program_id = p_program);
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;

drop function if exists admin_remove_prerequisite(int, int);
create or replace function admin_remove_prerequisite(p_course int, p_prerequisite int, p_program int default null)
returns text
language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    delete from course_prerequisites
    where course_id = p_course and prerequisite_id = p_prerequisite
      and (p_program is null or program_id is null or program_id = p_program);
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;

drop function if exists admin_prerequisite_candidates(int);
create or replace function admin_prerequisite_candidates(p_course int, p_program int default null)
returns table (course_id int, code text, title text, allowed boolean, reason text)
language plpgsql stable security definer set search_path = public as $$
begin
    if not is_admin() then raise exception 'not_allowed'; end if;
    return query
    with r as (
        select c.id, c.code, c.title,
               case when c.id = p_course then 'same_course'
                    when exists (select 1 from course_prerequisites x
                                 where x.course_id = p_course and x.prerequisite_id = c.id
                                   and (x.program_id is null or x.program_id is not distinct from p_program))
                        then 'already_exists'
                    when prerequisite_creates_cycle(p_course, c.id, p_program) then 'cycle_detected'
               end as reason
        from courses c
    )
    select r.id, r.code, r.title, r.reason is null, r.reason from r order by r.code;
end;
$$;

-- بيرجع كمان البرنامج اللي المتطلبات المعروضة تبعه (program_id / program_code):
-- البرنامج المطلوب، أو أول برنامج المادة في خطته لو الطلب لكل المواد.
drop function if exists admin_prerequisite_map(int);
create or replace function admin_prerequisite_map(p_program int default null)
returns table (course_id int, code text, title text, credits int, phase program_phase,
               requirement requirement_type, prerequisites jsonb, unlocks jsonb,
               plan_year int, plan_term int, program_id int, program_code text)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (is_admin() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select c.id, c.code, c.title, c.credits, pc.phase, pc.requirement,
           coalesce((select jsonb_agg(jsonb_build_object('course_id', p.id, 'code', p.code,
                                                          'title', p.title, 'min_grade', cp.min_grade)
                                      order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id
                       and (cp.program_id is null or cp.program_id = pc.program_id)), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object('course_id', d.id, 'code', d.code, 'title', d.title)
                                      order by d.code)
                     from course_prerequisites cp join courses d on d.id = cp.course_id
                     where cp.prerequisite_id = c.id
                       and (cp.program_id is null or cp.program_id = pc.program_id)), '[]'::jsonb),
           pc.plan_year::int, pc.plan_term::int, pc.program_id, pg.code
    from courses c
    left join lateral (
        select x.* from program_courses x
        where x.course_id = c.id and (p_program is null or x.program_id = p_program)
        order by x.program_id limit 1
    ) pc on true
    left join programs pg on pg.id = pc.program_id
    where p_program is null or pc.course_id is not null
    order by pc.plan_year nulls last, pc.plan_term, pc.phase nulls last, c.code;
end;
$$;

revoke execute on function admin_add_prerequisite(int, int, text, int), admin_update_prerequisite_grade(int, int, text, int),
    admin_remove_prerequisite(int, int, int), admin_prerequisite_candidates(int, int),
    admin_prerequisite_map(int) from public, anon;
grant execute on function admin_add_prerequisite(int, int, text, int), admin_update_prerequisite_grade(int, int, text, int),
    admin_remove_prerequisite(int, int, int), admin_prerequisite_candidates(int, int),
    admin_prerequisite_map(int) to authenticated;

-- ---- استيراد صفوف المتطلبات: عمود program اختياري (فاضي = مشترك) ----
create or replace function _imp_prerequisite(r jsonb)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_course_code text := _norm_course_code(r->>'course');
    v_pre_code    text := _norm_course_code(r->>'prerequisite');
    v_prog_code   text := upper(_jtext(r, 'program'));
    v_course int;
    v_pre    int;
    v_prog   int;
    v_grade  text := upper(coalesce(_jtext(r, 'min_grade'), 'D'));
    v_result text;
begin
    select id into v_course from courses where code = v_course_code;
    select id into v_pre from courses where code = v_pre_code;
    if v_prog_code is not null then
        select id into v_prog from programs where upper(code) = v_prog_code;
    end if;
    if v_course is null or v_pre is null then
        v_result := 'course_not_found';
    elsif v_prog_code is not null and v_prog is null then
        v_result := 'program_not_found';
    else
        v_result := admin_add_prerequisite(v_course, v_pre, v_grade, v_prog);
        if v_result = 'already_exists' then
            v_result := admin_update_prerequisite_grade(v_course, v_pre, v_grade, v_prog);
        end if;
    end if;
    return jsonb_build_object('result', v_result,
                              'key', coalesce(v_prog_code || ': ', '') || v_course_code || ' ← ' || v_pre_code,
                              'label', '');
end;
$$;
revoke execute on function _imp_prerequisite(jsonb) from public, anon, authenticated;

-- ---- الدوال اللي بتقرا أو بتكتب المتطلبات: بيتعدلوا في مكانهم ----
do $$
declare
    v_def text;
    v_new text;
    f record;
begin
    for f in
        select * from (values
            -- الأهلية: متطلبات برنامج الطالب + المشتركة
            ('check_eligibility',
             'where pr.course_id = v_course.id',
             'where pr.course_id = v_course.id
                 and (pr.program_id is null or pr.program_id = (select s2.program_id from students s2 where s2.id = p_student))'),
            -- خطة الطالب (مرتين: هل استوفى المتطلبات، وقائمتها)
            ('_student_plan',
             'where cp.course_id = c.id',
             'where cp.course_id = c.id and (cp.program_id is null or cp.program_id = st.program_id)'),
            ('my_offered_sections',
             'where cp.course_id = c.id',
             'where cp.course_id = c.id and (cp.program_id is null or cp.program_id = st.program_id)'),
            -- الحزم: متطلبات الورقة تبع البرنامج اللي اتعمل
            ('sm_create_regulation_package',
             'admin_add_prerequisite(v_course, v_pre_id, upper(coalesce(v_parts[2], ''D'')))',
             'admin_add_prerequisite(v_course, v_pre_id, upper(coalesce(v_parts[2], ''D'')), v_prog)'),
            ('sm_add_program_package',
             'admin_add_prerequisite(v_course, v_pre_id, upper(coalesce(v_parts[2], ''D'')))',
             'admin_add_prerequisite(v_course, v_pre_id, upper(coalesce(v_parts[2], ''D'')), v_prog)'),
            -- التصدير: كود البرنامج مع كل متطلب
            ('sm_export_data',
             '''min_grade'', cp.min_grade)',
             '''min_grade'', cp.min_grade, ''program'', pg.code)'),
            ('sm_export_data',
             'join courses x on x.id = cp.prerequisite_id)',
             'join courses x on x.id = cp.prerequisite_id
                left join programs pg on pg.id = cp.program_id)'),
            -- نسخ برنامج بينسخ متطلباته كمان
            ('sm_duplicate_program',
             'return query select ''ok'', v_new;',
             'insert into course_prerequisites (course_id, prerequisite_id, min_grade, program_id)
    select course_id, prerequisite_id, min_grade, v_new from course_prerequisites where program_id = p_id;

    return query select ''ok'', v_new;')
        ) as t(fn, old, new)
    loop
        select pg_get_functiondef(p.oid) into v_def
        from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = f.fn;
        if v_def is null or position(f.old in v_def) = 0 then
            raise exception 'marker not found in %: %', f.fn, f.old;
        end if;
        v_new := replace(v_def, f.old, f.new);
        execute v_new;
    end loop;
end;
$$;
