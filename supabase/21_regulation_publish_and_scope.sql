-- =====================================================================
-- 21_regulation_publish_and_scope.sql — نشر اللوائح، نطاق المنسق، ومعالج لائحة جديدة
--
-- 1) regulations.is_published: مسئول النظام هو اللي يحدد اللائحة تظهر للطلاب ولا لأ.
--    طالب برنامجه تابع للائحة غير منشورة: مفيش مواد متاحة ولا خطة، والإضافة بترفض
--    بكود `regulation_not_published`. اللائحة الجديدة بتبدأ مسودة (غير منشورة).
-- 2) حدود ساعات إضافية في اللائحة (لائحة 2022 مادة 9): 14 ساعة لمعدل أقل من 2.0،
--    و 8 ساعات في الصيفي لمعدل أقل من 3.0. لو فاضيين بتتطبق الحدود العادية (زي لائحة 2007).
-- 3) courses.min_earned_credits: مادة بتتطلب عدد ساعات منجزة (مشروع التخرج 1 = 115 ساعة).
-- 4) staff_programs: منسق البرنامج تابع لبرنامج أو أكتر. من غير تعيين بيشوف كل البرامج.
--    أدمن ومسئول النظام بيشوفوا كل حاجة. المرشد تابع لطلابه، والمدرس لشعبه.
-- 5) sm_create_regulation_package: لائحة + برنامج + خطة كاملة (مواد، مجموعات اختيارية، مواقع في
--    الخطة، متطلبات) في transaction واحدة، مع معاينة (dry run) قبل التطبيق.
-- =====================================================================

alter table regulations
    add column is_published          boolean      not null default true,
    add column max_credits_low       int          check (max_credits_low is null or max_credits_low > 0),
    add column low_gpa_threshold     numeric(3,2) not null default 2.00 check (low_gpa_threshold between 0 and 4),
    add column max_credits_summer_low int         check (max_credits_summer_low is null or max_credits_summer_low > 0);

alter table courses
    add column min_earned_credits int check (min_earned_credits is null or min_earned_credits > 0);

create table staff_programs (
    user_id    uuid not null references profiles(id) on delete cascade,
    program_id int  not null references programs(id) on delete cascade,
    primary key (user_id, program_id)
);
alter table staff_programs enable row level security;   -- من غير policies: الوصول من الـ functions بس
revoke all on staff_programs from anon, authenticated;

-- ---------------------------------------------------------------------
-- helpers داخلية (مش بتتنادى من التطبيق)
-- ---------------------------------------------------------------------
create function student_regulation_published(p_student uuid)
returns boolean language sql stable security definer set search_path = public as $$
    select coalesce((select r.is_published
                     from students st
                     join programs p    on p.id = st.program_id
                     join regulations r on r.id = p.regulation_id
                     where st.id = p_student), true);
$$;

create function staff_sees_program(p_program int)
returns boolean language sql stable security definer set search_path = public as $$
    select is_admin() or (
        current_user_role() = 'coordinator' and (
            not exists (select 1 from staff_programs where user_id = auth.uid())
            or exists (select 1 from staff_programs where user_id = auth.uid() and program_id = p_program)));
$$;

create function staff_sees_course(p_course int)
returns boolean language sql stable security definer set search_path = public as $$
    select is_admin() or exists (select 1 from program_courses pc
                                 where pc.course_id = p_course and staff_sees_program(pc.program_id));
$$;

revoke execute on function student_regulation_published(uuid), staff_sees_program(int),
                           staff_sees_course(int) from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- الحد الأقصى للساعات (مادة 9) بالحدود الجديدة
-- ---------------------------------------------------------------------
create or replace function max_credits(p_student uuid, p_semester int)
returns int language sql stable security definer set search_path = public as $$
    select case
        when (select term from semesters where id = p_semester) = 'summer' then
            case when coalesce(student_gpa(p_student), 0) >= r.high_gpa_threshold
                 then r.max_credits_summer
                 else coalesce(r.max_credits_summer_low, r.max_credits_summer) end
        when coalesce(student_gpa(p_student), 0) >= r.high_gpa_threshold then r.max_credits_high
        when student_gpa(p_student) is not null and student_gpa(p_student) < r.low_gpa_threshold
             then coalesce(r.max_credits_low, r.max_credits_default)
        else r.max_credits_default end
    from students st
    join programs p    on p.id = st.program_id
    join regulations r on r.id = p.regulation_id
    where st.id = p_student;
$$;

-- ---------------------------------------------------------------------
-- حفظ لائحة بالحدود الجديدة + النشر
-- ---------------------------------------------------------------------
drop function sm_save_regulation(int, text, text, text, int, int, int, numeric, int);

create function sm_save_regulation(
    p_id int, p_code text, p_name_ar text, p_name_en text, p_year int,
    p_max_default int, p_max_high int, p_threshold numeric, p_max_summer int,
    p_max_low int default null, p_low_threshold numeric default 2.0, p_max_summer_low int default null)
returns table(result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(trim(coalesce(p_code, '')));
    v_low_th numeric := coalesce(p_low_threshold, 2.0);
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_system_manager() then v_result := 'not_allowed';
    elsif v_code !~ '^[A-Z0-9_-]{2,20}$' then v_result := 'invalid_code';
    elsif trim(coalesce(p_name_ar, '')) = '' then v_result := 'invalid_name';
    elsif p_max_default is null or p_max_high is null or p_max_summer is null or p_threshold is null
          or p_max_default < 1 or p_max_high < p_max_default or p_max_summer < 1
          or p_threshold < 0 or p_threshold > 4
          or v_low_th < 0 or v_low_th > 4
          or (p_max_low is not null and (p_max_low < 1 or p_max_low > p_max_default))
          or (p_max_summer_low is not null and (p_max_summer_low < 1 or p_max_summer_low > p_max_summer))
          then v_result := 'invalid_value';
    elsif exists (select 1 from regulations where code = v_code and id is distinct from p_id) then
        v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from regulations where id = p_id) then
        v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into regulations (code, name_ar, name_en, effective_year, max_credits_default,
                                     max_credits_high, high_gpa_threshold, max_credits_summer,
                                     max_credits_low, low_gpa_threshold, max_credits_summer_low, is_published)
            values (v_code, trim(p_name_ar), nullif(trim(coalesce(p_name_en, '')), ''), p_year,
                    p_max_default, p_max_high, p_threshold, p_max_summer,
                    p_max_low, v_low_th, p_max_summer_low, false)
            returning id into v_id;
        else
            update regulations set code = v_code, name_ar = trim(p_name_ar),
                   name_en = nullif(trim(coalesce(p_name_en, '')), ''), effective_year = p_year,
                   max_credits_default = p_max_default, max_credits_high = p_max_high,
                   high_gpa_threshold = p_threshold, max_credits_summer = p_max_summer,
                   max_credits_low = p_max_low, low_gpa_threshold = v_low_th,
                   max_credits_summer_low = p_max_summer_low
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- نشر لائحة (تظهر لطلابها) أو إخفاؤها. النشر محتاج برنامج واحد على الأقل وله خطة.
create function sm_set_regulation_published(p_id int, p_published boolean)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from regulations where id = p_id) then return 'not_found'; end if;
    if p_published and not exists (
        select 1 from programs p where p.regulation_id = p_id
          and exists (select 1 from program_courses pc where pc.program_id = p.id)) then
        return 'empty_plan';
    end if;
    update regulations set is_published = coalesce(p_published, false) where id = p_id;
    return 'ok';
end;
$$;

-- ---------------------------------------------------------------------
-- الطالب: اللائحة غير المنشورة بتخفي المواد المتاحة والخطة، والتسجيل بيترفض
-- ---------------------------------------------------------------------
do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.check_eligibility(uuid, integer)'::regprocedure);
    v_new := replace(v_def, 'if not exists (select 1 from program_courses pc join students st',
        E'if not student_regulation_published(p_student) then return ''regulation_not_published''; end if;\n\n    if not exists (select 1 from program_courses pc join students st');
    if v_new = v_def then raise exception 'check_eligibility: marker 1 not found'; end if;
    v_def := v_new;
    v_new := replace(v_def, 'if v_course.kind = ''project'' and v_sem.term = ''summer'' then',
        E'if v_course.min_earned_credits is not null\n       and earned_credits(p_student) < v_course.min_earned_credits then\n        return ''min_credits_not_met'';\n    end if;\n\n    if v_course.kind = ''project'' and v_sem.term = ''summer'' then');
    if v_new = v_def then raise exception 'check_eligibility: marker 2 not found'; end if;
    execute v_new;

    v_def := pg_get_functiondef('public.my_offered_sections()'::regprocedure);
    v_new := replace(v_def, 'order by pc.plan_year nulls last',
        E'where student_regulation_published(auth.uid())\n    order by pc.plan_year nulls last');
    if v_new = v_def then raise exception 'my_offered_sections: marker not found'; end if;
    execute v_new;
end $$;

create or replace function my_study_plan()
returns setof student_plan_row language sql stable security definer set search_path = public as $$
    select * from _student_plan(auth.uid()) where student_regulation_published(auth.uid());
$$;

-- لائحة وبرنامج الطالب الحالي وهل هي منشورة (الصفحة الرئيسية بتعرض تنبيه لو لأ)
create function my_regulation()
returns jsonb language sql stable security definer set search_path = public as $$
    select jsonb_build_object(
        'program_code', p.code, 'program_name', p.name_ar, 'total_credits', p.total_credits,
        'regulation_code', r.code, 'regulation_name', r.name_ar, 'published', r.is_published)
    from students st
    join programs p    on p.id = st.program_id
    join regulations r on r.id = p.regulation_id
    where st.id = auth.uid();
$$;

-- ---------------------------------------------------------------------
-- نطاق كل حساب: البرامج واللوائح اللي بيشتغل عليها
-- ---------------------------------------------------------------------
create function my_scope()
returns jsonb language sql stable security definer set search_path = public as $$
    with me as (select current_user_role() as role),
    visible as (
        select distinct p.id
        from programs p, me
        where case me.role
            when 'student' then p.id = (select program_id from students where id = auth.uid())
            when 'advisor' then p.id in (select program_id from students where advisor_id = auth.uid())
            when 'instructor' then p.id in (
                select pc.program_id from sections s join program_courses pc on pc.course_id = s.course_id
                where s.instructor_id = auth.uid())
            when 'coordinator' then staff_sees_program(p.id)
            else true end)
    select jsonb_build_object(
        'role', (select role from me),
        'all', (select (role in ('admin', 'system_manager')
                        or (role = 'coordinator'
                            and not exists (select 1 from staff_programs where user_id = auth.uid()))) from me),
        'programs', coalesce((
            select jsonb_agg(jsonb_build_object(
                'id', p.id, 'code', p.code, 'name', p.name_ar,
                'regulation_code', r.code, 'regulation_name', r.name_ar, 'published', r.is_published)
                order by p.code)
            from visible v join programs p on p.id = v.id join regulations r on r.id = p.regulation_id),
            '[]'::jsonb));
$$;

-- ---------------------------------------------------------------------
-- المنسق: بيشوف طلاب وطلبات وشعب وإنذارات برامجه بس
-- ---------------------------------------------------------------------
do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.admin_list_students()'::regprocedure);
    v_new := replace(v_def, 'order by pr.university_code;', 'where staff_sees_program(st.program_id)' || E'\n    order by pr.university_code;');
    if v_new = v_def then raise exception 'admin_list_students: marker not found'; end if;
    execute v_new;

    v_def := pg_get_functiondef('public.coordinator_requests()'::regprocedure);
    v_new := replace(v_def, 'where r.status = ''pending_coordinator'' or r.coordinator_decided_at is not null',
        'where staff_sees_program(st.program_id)' || E'\n      and (r.status = ''pending_coordinator'' or r.coordinator_decided_at is not null)');
    if v_new = v_def then raise exception 'coordinator_requests: marker not found'; end if;
    execute v_new;

    v_def := pg_get_functiondef('public.staff_warnings(integer)'::regprocedure);
    v_new := replace(v_def, 'where p_semester is null or w.semester_id = p_semester',
        'where staff_sees_program(st.program_id) and (p_semester is null or w.semester_id = p_semester)');
    if v_new = v_def then raise exception 'staff_warnings: marker not found'; end if;
    execute v_new;

    v_def := pg_get_functiondef('public.staff_sections(integer)'::regprocedure);
    v_new := replace(v_def, 'where s.semester_id = coalesce(',
        'where staff_sees_course(c.id) and s.semester_id = coalesce(');
    if v_new = v_def then raise exception 'staff_sections: marker not found'; end if;
    execute v_new;

    v_def := pg_get_functiondef('public.coordinator_decide(integer, boolean, text)'::regprocedure);
    v_new := replace(v_def, 'if not found or r.status <> ''pending_coordinator'' then return ''wrong_status''; end if;',
        'if not found or r.status <> ''pending_coordinator'' then return ''wrong_status''; end if;' || E'\n' ||
        '    if not staff_sees_program((select program_id from students where id = r.student_id)) then' || E'\n' ||
        '        return ''not_allowed'';' || E'\n    end if;');
    if v_new = v_def then raise exception 'coordinator_decide: marker not found'; end if;
    execute v_new;
end $$;

create or replace function staff_overview()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
    v_sem semesters%rowtype;
begin
    if not (is_admin() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    select * into v_sem from semesters where is_current;
    return jsonb_build_object(
        'semester', case when v_sem.id is null then null
                    else jsonb_build_object('id', v_sem.id, 'academic_year', v_sem.academic_year,
                                            'term', v_sem.term, 'add_deadline', v_sem.add_deadline,
                                            'registration_opens', v_sem.registration_opens) end,
        'requests', jsonb_build_object(
            'pending_advisor',     (select count(*) from registration_requests rr join students s on s.id = rr.student_id
                                    where rr.semester_id = v_sem.id and rr.status = 'pending_advisor' and staff_sees_program(s.program_id)),
            'pending_coordinator', (select count(*) from registration_requests rr join students s on s.id = rr.student_id
                                    where rr.semester_id = v_sem.id and rr.status = 'pending_coordinator' and staff_sees_program(s.program_id)),
            'approved',            (select count(*) from registration_requests rr join students s on s.id = rr.student_id
                                    where rr.semester_id = v_sem.id and rr.status = 'approved' and staff_sees_program(s.program_id)),
            'rejected',            (select count(*) from registration_requests rr join students s on s.id = rr.student_id
                                    where rr.semester_id = v_sem.id and rr.status = 'rejected' and staff_sees_program(s.program_id)),
            'draft',               (select count(*) from registration_requests rr join students s on s.id = rr.student_id
                                    where rr.semester_id = v_sem.id and rr.status = 'draft' and staff_sees_program(s.program_id))),
        'students', jsonb_build_object(
            'total',  (select count(*) from students where staff_sees_program(program_id)),
            'active', (select count(*) from students where status = 'active' and staff_sees_program(program_id))),
        'sections', jsonb_build_object(
            'total',  (select count(*) from sections where semester_id = v_sem.id and staff_sees_course(course_id)),
            'full',   (select count(*) from sections where semester_id = v_sem.id and staff_sees_course(course_id)
                       and enrolled_count >= capacity),
            'nearly_full', (select count(*) from sections where semester_id = v_sem.id and staff_sees_course(course_id)
                            and enrolled_count < capacity and enrolled_count * 10 >= capacity * 9)),
        'waitlist', (select count(*) from waitlist w join sections s on s.id = w.section_id
                     where s.semester_id = v_sem.id and staff_sees_course(s.course_id)),
        'warnings', (select count(*) from academic_warnings aw join students s on s.id = aw.student_id
                     where aw.semester_id = v_sem.id and staff_sees_program(s.program_id)));
end;
$$;

-- تعيين برامج المنسق (مصفوفة فاضية = كل البرامج)
create function sm_set_staff_programs(p_user uuid, p_programs int[])
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    if not exists (select 1 from profiles where id = p_user) then return 'user_not_found'; end if;
    if (select role from profiles where id = p_user) <> 'coordinator' then return 'not_a_coordinator'; end if;
    if exists (select 1 from unnest(coalesce(p_programs, '{}')) x
               where not exists (select 1 from programs where id = x)) then
        return 'program_not_found';
    end if;
    delete from staff_programs where user_id = p_user;
    insert into staff_programs (user_id, program_id)
    select p_user, x from unnest(coalesce(p_programs, '{}')) x group by x;
    return 'ok';
end;
$$;

-- قايمة الحسابات: اللائحة بتاعة الطالب وبرامج المنسق
drop function sm_list_users();

create function sm_list_users()
returns table(id uuid, university_code text, full_name text, role user_role, phone text, status text,
              program_id int, program_code text, advisor_id uuid, advisor_name text,
              admission_semester int, record_count bigint,
              regulation_code text, staff_program_ids int[])
language plpgsql stable security definer set search_path = public as $$
begin
    if not is_system_manager() then raise exception 'not_allowed'; end if;
    return query
    select p.id, p.university_code, p.full_name, p.role, p.phone,
           st.status, st.program_id, pr.code, st.advisor_id, adv.full_name, st.admission_semester,
           case when st.id is null then 0::bigint
                else (select count(*) from course_attempts a where a.student_id = st.id)
                   + (select count(*) from enrollments e where e.student_id = st.id) end,
           rg.code,
           coalesce((select array_agg(sp.program_id order by sp.program_id)
                     from staff_programs sp where sp.user_id = p.id), '{}')
    from profiles p
    left join students st on st.id = p.id
    left join programs pr on pr.id = st.program_id
    left join regulations rg on rg.id = pr.regulation_id
    left join profiles adv on adv.id = st.advisor_id
    order by (p.role = 'student'), p.role, p.university_code;
end;
$$;

-- ---------------------------------------------------------------------
-- نقل البيانات: الحدود الجديدة وmin_earned_credits
-- ---------------------------------------------------------------------
create or replace function _imp_regulation(r jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_code text := upper(coalesce(_jtext(r, 'code'), ''));
    v_id   int;
    v_res  record;
begin
    select id into v_id from regulations where code = v_code;
    select * into v_res from sm_save_regulation(v_id, v_code, _jtext(r, 'name_ar'), _jtext(r, 'name_en'),
        _jint(r, 'effective_year'), coalesce(_jint(r, 'max_credits_default'), 18),
        coalesce(_jint(r, 'max_credits_high'), 21), coalesce(_jnum(r, 'high_gpa_threshold'), 3.0),
        coalesce(_jint(r, 'max_credits_summer'), 9),
        _jint(r, 'max_credits_low'), coalesce(_jnum(r, 'low_gpa_threshold'), 2.0),
        _jint(r, 'max_credits_summer_low'));
    return jsonb_build_object('result', v_res.result, 'key', v_code, 'label', _jtext(r, 'name_ar'));
end;
$$;

create or replace function _imp_course(r jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_code text := _norm_course_code(r->>'code');
    v_id   int;
    v_res  record;
begin
    select id into v_id from courses where code = v_code;
    select * into v_res from sm_save_course(v_id, v_code, _jtext(r, 'title'), _jint(r, 'credits'),
        coalesce(_jint(r, 'lecture'), 0), coalesce(_jint(r, 'exercise'), 0), coalesce(_jint(r, 'lab'), 0),
        lower(coalesce(_jtext(r, 'kind'), 'regular')), _jbool(r, 'counts_in_gpa', true));
    if v_res.result = 'ok' and r ? 'min_earned_credits' then
        update courses set min_earned_credits = _jint(r, 'min_earned_credits') where code = v_code;
    end if;
    return jsonb_build_object('result', v_res.result, 'key', v_code, 'label', _jtext(r, 'title'));
end;
$$;

do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.sm_export_data(text[])'::regprocedure);
    v_new := replace(v_def, '''high_gpa_threshold'', g.high_gpa_threshold, ''max_credits_summer'', g.max_credits_summer)',
        '''high_gpa_threshold'', g.high_gpa_threshold, ''max_credits_summer'', g.max_credits_summer,' || E'\n' ||
        '                    ''max_credits_low'', g.max_credits_low, ''low_gpa_threshold'', g.low_gpa_threshold,' || E'\n' ||
        '                    ''max_credits_summer_low'', g.max_credits_summer_low)');
    if v_new = v_def then raise exception 'sm_export_data: marker 1 not found'; end if;
    v_def := v_new;
    v_new := replace(v_def, '''counts_in_gpa'', c.counts_in_gpa)',
        '''counts_in_gpa'', c.counts_in_gpa, ''min_earned_credits'', c.min_earned_credits)');
    if v_new = v_def then raise exception 'sm_export_data: marker 2 not found'; end if;
    execute v_new;
end $$;

-- ---------------------------------------------------------------------
-- معالج لائحة جديدة: لائحة + برنامج + ورقة الخطة (CSV) في خطوة واحدة
--
-- p_regulation: {code, name_ar, name_en, effective_year, max_credits_default, max_credits_high,
--                high_gpa_threshold, max_credits_summer, max_credits_low, low_gpa_threshold,
--                max_credits_summer_low}
-- p_program:    {code, name_ar, name_en, total_credits, max_main_terms, min_credits_per_term}
-- p_rows:       type (course | group), code, title, credits, lecture, exercise, lab, kind,
--               year (0..4), term (1|2), group, prerequisites ("ELE 111;EMP 012:C"), min_earned_credits
--   صف group: code = كود المجموعة، title = اسمها، credits = الحد الأدنى من ساعاتها، year = مرحلتها.
-- المادة الموجودة بنفس الكود بتتستخدم زي ما هي لو الاسم والساعات متطابقين، غير كده `course_differs`
-- (عشان مادة مشتركة مع لائحة تانية متتغيرش من ورا اللائحة دي).
-- بيرجع نفس شكل sm_import_rows، والصف 0 للائحة والبرنامج والتحقق من مجموع الساعات.
-- اللائحة بتتعمل غير منشورة.
-- ---------------------------------------------------------------------
create function _pkg_row(p_row int, p_code text, p_name text, p_result text)
returns jsonb language sql stable as $$
    select jsonb_build_object('row', p_row, 'code', coalesce(p_code, ''), 'name', coalesce(p_name, ''),
                              'result', p_result, 'password', null);
$$;

create function _pkg_phase(p_year int)
returns text language sql immutable as $$
    select case when p_year is null then 'specialized' when p_year = 0 then 'preparatory'
                when p_year <= 2 then 'basic' else 'specialized' end;
$$;

create function sm_create_regulation_package(
    p_regulation jsonb, p_program jsonb, p_rows jsonb, p_dry_run boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_out     jsonb := '[]'::jsonb;
    v_applied boolean := true;
    v_reg     int;
    v_prog    int;
    v_n       int;
    v_row     jsonb;
    v_res     record;
    v_result  text;
    v_type    text;
    v_code    text;
    v_title   text;
    v_credits int;
    v_year    int;
    v_term    int;
    v_course  int;
    v_group   int;
    v_gcode   text;
    v_exist   courses%rowtype;
    v_cell    text;
    v_item    text;
    v_parts   text[];
    v_pre_id  int;
    v_total   int;
    v_plan    int;
    v_failed  int;
begin
    if not is_system_manager() then return jsonb_build_object('result', 'not_allowed'); end if;
    if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) = 0 then
        return jsonb_build_object('result', 'empty');
    end if;
    if jsonb_array_length(p_rows) > 2000 then return jsonb_build_object('result', 'too_many'); end if;

    begin
        -- اللائحة
        select * into v_res from sm_save_regulation(null,
            upper(coalesce(_jtext(p_regulation, 'code'), '')), _jtext(p_regulation, 'name_ar'),
            _jtext(p_regulation, 'name_en'), _jint(p_regulation, 'effective_year'),
            coalesce(_jint(p_regulation, 'max_credits_default'), 18),
            coalesce(_jint(p_regulation, 'max_credits_high'), 21),
            coalesce(_jnum(p_regulation, 'high_gpa_threshold'), 3.0),
            coalesce(_jint(p_regulation, 'max_credits_summer'), 9),
            _jint(p_regulation, 'max_credits_low'), coalesce(_jnum(p_regulation, 'low_gpa_threshold'), 2.0),
            _jint(p_regulation, 'max_credits_summer_low'));
        v_reg := v_res.saved_id;
        v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_regulation, 'code'), '')),
                                   _jtext(p_regulation, 'name_ar'), v_res.result);

        -- البرنامج
        if v_reg is not null then
            select * into v_res from sm_save_program(null, v_reg,
                upper(coalesce(_jtext(p_program, 'code'), '')), _jtext(p_program, 'name_ar'),
                _jtext(p_program, 'name_en'), _jint(p_program, 'total_credits'),
                coalesce(_jint(p_program, 'max_main_terms'), 20), _jint(p_program, 'min_credits_per_term'));
            v_prog := v_res.saved_id;
            v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_program, 'code'), '')),
                                       _jtext(p_program, 'name_ar'), v_res.result);
        end if;

        if v_prog is not null then
            -- 1) المجموعات الاختيارية
            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) <> 'group' then continue; end if;
                v_code := upper(coalesce(_jtext(v_row, 'code'), ''));
                select s.result into v_result from sm_save_elective_group(null, v_prog, v_code,
                    _jtext(v_row, 'title'), _pkg_phase(_jint(v_row, 'year')), _jint(v_row, 'credits')) s;
                v_out := v_out || _pkg_row(v_n, v_code, _jtext(v_row, 'title'), v_result);
            end loop;

            -- 2) المواد ومكانها في الخطة
            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) = 'group' then continue; end if;
                v_code    := _norm_course_code(v_row->>'code');
                v_title   := _jtext(v_row, 'title');
                v_credits := _jint(v_row, 'credits');
                v_year    := _jint(v_row, 'year');
                v_term    := _jint(v_row, 'term');
                v_gcode   := upper(_jtext(v_row, 'group'));
                v_course  := null;
                v_group   := null;
                v_result  := 'ok';

                select * into v_exist from courses where code = v_code;
                if found then
                    if v_exist.title is distinct from trim(coalesce(v_title, ''))
                       or v_exist.credits is distinct from v_credits then
                        v_result := 'course_differs';
                    else
                        v_course := v_exist.id;
                    end if;
                else
                    select * into v_res from sm_save_course(null, v_code, v_title, v_credits,
                        coalesce(_jint(v_row, 'lecture'), 0), coalesce(_jint(v_row, 'exercise'), 0),
                        coalesce(_jint(v_row, 'lab'), 0), lower(coalesce(_jtext(v_row, 'kind'), 'regular')), true);
                    v_result := v_res.result;
                    v_course := v_res.saved_id;
                    if v_result = 'ok' and _jint(v_row, 'min_earned_credits') is not null then
                        update courses set min_earned_credits = _jint(v_row, 'min_earned_credits')
                        where id = v_course;
                    end if;
                end if;

                if v_result = 'ok' and v_gcode is not null then
                    select id into v_group from elective_groups where program_id = v_prog and code = v_gcode;
                    if v_group is null then v_result := 'group_not_found'; end if;
                end if;

                if v_result = 'ok' then
                    v_result := sm_set_plan_course(v_prog, v_course, _pkg_phase(v_year),
                        case when v_group is null then 'compulsory' else 'elective' end,
                        v_group, v_year, v_term);
                end if;
                v_out := v_out || _pkg_row(v_n, v_code, v_title, v_result);
            end loop;

            -- 3) المتطلبات السابقة (بعد ما كل المواد اتضافت)
            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                v_cell := _jtext(v_row, 'prerequisites');
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) = 'group' or v_cell is null then continue; end if;
                v_code := _norm_course_code(v_row->>'code');
                select id into v_course from courses where code = v_code;
                if v_course is null then continue; end if;   -- فشلت فوق وهتتعد هناك

                foreach v_item in array regexp_split_to_array(v_cell, '\s*;\s*') loop
                    if trim(v_item) = '' then continue; end if;
                    v_parts := regexp_split_to_array(v_item, '\s*:\s*');
                    select id into v_pre_id from courses where code = _norm_course_code(v_parts[1]);
                    if v_pre_id is null then
                        v_result := 'course_not_found';
                    else
                        v_result := admin_add_prerequisite(v_course, v_pre_id, upper(coalesce(v_parts[2], 'D')));
                        if v_result = 'already_exists' then v_result := 'ok'; end if;
                    end if;
                    if v_result <> 'ok' then
                        v_out := v_out || _pkg_row(v_n, v_code || ' ← ' || _norm_course_code(v_parts[1]),
                                                   _jtext(v_row, 'title'), v_result);
                    end if;
                end loop;
            end loop;

            -- 4) مجموع ساعات الخطة لازم يساوي ساعات البرنامج
            select coalesce(sum(c.credits), 0) into v_plan
            from program_courses pc join courses c on c.id = pc.course_id
            where pc.program_id = v_prog and pc.requirement = 'compulsory';
            v_plan := v_plan + coalesce((select sum(min_credits) from elective_groups where program_id = v_prog), 0);
            select total_credits into v_total from programs where id = v_prog;
            if v_plan <> v_total then
                v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_program, 'code'), '')),
                                           v_plan || ' / ' || v_total, 'credits_mismatch');
            end if;
        end if;

        select count(*) into v_failed from jsonb_array_elements(v_out) x where x->>'result' <> 'ok';
        if p_dry_run or v_failed > 0 then raise exception 'rollback_import'; end if;
    exception when raise_exception then
        if sqlerrm <> 'rollback_import' then raise; end if;
        v_applied := false;
    end;

    select count(*) into v_failed from jsonb_array_elements(v_out) x where x->>'result' <> 'ok';
    return jsonb_build_object('result', 'ok', 'applied', v_applied, 'dry_run', p_dry_run,
                              'total', jsonb_array_length(p_rows), 'failed', v_failed,
                              'plan_credits', v_plan, 'program_credits', v_total, 'rows', v_out);
end;
$$;

-- ---------------------------------------------------------------------
-- الصلاحيات: ممنوع anon، والـ helpers الداخلية مقفولة على authenticated كمان
-- ---------------------------------------------------------------------
revoke execute on function
    sm_save_regulation(int, text, text, text, int, int, int, numeric, int, int, numeric, int),
    sm_set_regulation_published(int, boolean),
    sm_set_staff_programs(uuid, int[]),
    sm_list_users(),
    sm_create_regulation_package(jsonb, jsonb, jsonb, boolean),
    my_regulation(),
    my_scope()
from public, anon;

revoke execute on function _pkg_row(int, text, text, text), _pkg_phase(int)
from public, anon, authenticated;
