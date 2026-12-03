-- 37: هيكلة الأدوار حوالين المرشد الأكاديمي.
-- 1) مفيش دور منفصل لعضو هيئة التدريس: الدكتور هو المرشد الأكاديمي، ولو بيدرّس شعبة بيشوفها ويرصد درجاتها
--    من نفس الحساب. حسابات instructor اتحولت advisor، وقيمة الـ enum فضلت عشان الداتا القديمة بس.
-- 2) عدد الطلاب اللي كل دكتور بيشرف عليهم: profiles.advisor_capacity (null = من غير حد).
--    تعيين مرشد لطالب بيترفض advisor_full لو اكتمل العدد، ومسئول النظام بيحدد العدد وبيوزع الطلاب.
-- 3) طلب التسجيل بيوصل للمرشد (والمنسق) ومعاه ملاحظات بتتحسب تلقائيًا + ملاحظة من الطالب.

-- ============ 1) المرشد هو اللي بيدرّس ============
update profiles set role = 'advisor' where role = 'instructor';

-- عدد طلاب المرشد، وملاحظة الطالب على طلبه (قبل تعديل الدوال اللي بتستخدمهم)
alter table profiles add column if not exists advisor_capacity int check (advisor_capacity >= 0);
alter table registration_requests add column if not exists student_note text
    check (student_note is null or length(student_note) <= 500);

do $$
declare
    v_def text;
    v_new text;
    v_pat text;
    f record;
begin
    for f in
        select * from (values
            ('instructor_sections', $p$current_user_role\(\) is distinct from 'instructor'$p$,
             $r$current_user_role() not in ('advisor', 'instructor')$r$),
            ('instructor_roster', $p$current_user_role\(\) is distinct from 'instructor'$p$,
             $r$current_user_role() not in ('advisor', 'instructor')$r$),
            ('instructor_set_grade', $p$current_user_role\(\) is distinct from 'instructor'$p$,
             $r$current_user_role() not in ('advisor', 'instructor')$r$),
            ('admin_save_section', $p$role = 'instructor'\)$p$,
             $r$role in ('advisor', 'instructor'))$r$),
            -- نطاق المرشد: برامج طلابه + برامج المواد اللي بيدرّسها
            ('my_scope', $p$when 'advisor' then p\.id in \(select program_id from students where advisor_id = auth\.uid\(\)\)$p$,
             $r$when 'advisor' then (p.id in (select program_id from students where advisor_id = auth.uid())
                                  or p.id in (select pc.program_id from sections s
                                              join program_courses pc on pc.course_id = s.course_id
                                              where s.instructor_id = auth.uid()))$r$),
            -- الاستيراد: instructor بقت advisor
            ('_imp_user', $p$if v_role_t not in \('student', 'advisor', 'coordinator', 'admin', 'instructor'\) then$p$,
             $r$if v_role_t = 'instructor' then v_role_t := 'advisor'; end if;
    if v_role_t not in ('student', 'advisor', 'coordinator', 'admin') then$r$),
            ('sm_import_users', $p$if v_role_t not in \('student', 'advisor', 'coordinator', 'admin', 'instructor'\) then$p$,
             $r$if v_role_t = 'instructor' then v_role_t := 'advisor'; end if;
            if v_role_t not in ('student', 'advisor', 'coordinator', 'admin') then$r$),
            ('sm_create_user', $p$_create_user\(p_code, p_name, p_role,$p$,
             $r$_create_user(p_code, p_name, case when p_role = 'instructor' then 'advisor'::user_role else p_role end,$r$),
            -- ============ 2) عدد طلاب المرشد ============
            ('_create_user', $p$then v_result := 'advisor_not_found';$p$,
             $r$then v_result := 'advisor_not_found';
    elsif p_role = 'student' and p_advisor is not null and not _advisor_has_room(p_advisor, null) then
        v_result := 'advisor_full';$r$),
            ('sm_update_user', $p$then return 'advisor_not_found'; end if;$p$,
             $r$then return 'advisor_not_found'; end if;
        if p_advisor is not null and not _advisor_has_room(p_advisor, p_user) then return 'advisor_full'; end if;$r$),
            -- ============ 3) ملاحظة الطالب في my_registration ============
            ('my_registration', $p$'advisor_note', advisor_note,$p$,
             $r$'student_note', student_note, 'advisor_note', advisor_note,$r$)
        ) as t(fn, pattern, repl)
    loop
        select pg_get_functiondef(p.oid) into v_def
        from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = f.fn;
        -- المسافات في النمط بتطابق أي مسافات أو سطور جديدة في تعريف الدالة
        v_pat := replace(f.pattern, ' ', '\s+');
        if v_def is null or v_def !~ v_pat then
            raise exception 'marker not found in %: %', f.fn, f.pattern;
        end if;
        v_new := regexp_replace(v_def, v_pat, f.repl, 'g');
        execute v_new;
    end loop;
end;
$$;

-- ============ 2) عدد طلاب المرشد ============

-- الطلاب اللي بيشغلوا مكان عند المرشد (المتخرج والمنسحب والمفصول مش بيتحسبوا)
create or replace function _advisor_load(p_advisor uuid) returns int
language sql stable security definer set search_path = public as $$
    select count(*)::int from students
    where advisor_id = p_advisor and status in ('active', 'postponed');
$$;

-- فيه مكان لطالب كمان؟ [p_student] لو الطالب أصلًا عند المرشد ده مش بيتحسب مرتين.
create or replace function _advisor_has_room(p_advisor uuid, p_student uuid) returns boolean
language sql stable security definer set search_path = public as $$
    select p.advisor_capacity is null
        or exists (select 1 from students s where s.id = p_student and s.advisor_id = p_advisor)
        or _advisor_load(p_advisor) < p.advisor_capacity
    from profiles p where p.id = p_advisor;
$$;
revoke execute on function _advisor_load(uuid), _advisor_has_room(uuid, uuid) from public, anon, authenticated;

-- المرشدين ومعاهم عدد طلابهم والحد الأقصى وبرامج طلابهم
create or replace function sm_advisor_loads()
returns table (advisor_id uuid, university_code text, full_name text, students int, capacity int,
               programs text[])
language plpgsql stable security definer set search_path = public as $$
begin
    if not is_system_manager() then raise exception 'not_allowed'; end if;
    return query
    select p.id, p.university_code, p.full_name, _advisor_load(p.id), p.advisor_capacity,
           coalesce((select array_agg(distinct pr.code order by pr.code)
                     from students s join programs pr on pr.id = s.program_id
                     where s.advisor_id = p.id), '{}')
    from profiles p
    where p.role = 'advisor'
    order by p.full_name;
end;
$$;

create or replace function sm_set_advisor_capacity(p_user uuid, p_capacity int)
returns text
language plpgsql security definer set search_path = public as $$
declare v_role user_role;
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    select role into v_role from profiles where id = p_user;
    if not found then return 'user_not_found'; end if;
    if v_role <> 'advisor' then return 'not_an_advisor'; end if;
    if p_capacity is not null and (p_capacity < 0 or p_capacity > 1000) then return 'invalid_value'; end if;
    if p_capacity is not null and p_capacity < _advisor_load(p_user) then return 'capacity_below_assigned'; end if;
    update profiles set advisor_capacity = p_capacity where id = p_user;
    return 'ok';
end;
$$;

-- توزيع الطلاب اللي ملهمش مرشد على المرشدين اللي ليهم حد وفيه مكان عندهم.
-- الأولوية للمرشد اللي عنده طلاب من نفس البرنامج، وبعدين الأقل امتلاءً. فحص ثم تطبيق.
create or replace function sm_distribute_advisees(p_program int default null, p_dry_run boolean default true)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_rows jsonb := '[]';
    v_assigned int := 0;
    v_remaining int := 0;
    v_student record;
    v_adv record;
begin
    if not is_system_manager() then return jsonb_build_object('result', 'not_allowed'); end if;
    begin
        for v_student in
            select s.id, s.program_id, p.university_code, p.full_name
            from students s join profiles p on p.id = s.id
            where s.advisor_id is null and s.status in ('active', 'postponed')
              and (p_program is null or s.program_id = p_program)
            order by s.program_id, p.university_code
        loop
            select a.id, a.university_code, a.full_name into v_adv
            from profiles a
            where a.role = 'advisor' and a.advisor_capacity is not null
              and _advisor_load(a.id) < a.advisor_capacity
            order by exists (select 1 from students x where x.advisor_id = a.id and x.program_id = v_student.program_id) desc,
                     _advisor_load(a.id)::numeric / greatest(a.advisor_capacity, 1),
                     a.university_code
            limit 1;
            if v_adv.id is null then
                v_remaining := v_remaining + 1;
                continue;
            end if;
            update students set advisor_id = v_adv.id where id = v_student.id;
            v_assigned := v_assigned + 1;
            v_rows := v_rows || jsonb_build_object('code', v_student.university_code, 'name', v_student.full_name,
                                                   'advisor_code', v_adv.university_code, 'advisor_name', v_adv.full_name);
            v_adv := null;
        end loop;
        if p_dry_run then raise exception 'dry_run'; end if;
    exception when raise_exception then
        if sqlerrm <> 'dry_run' then raise; end if;
    end;
    return jsonb_build_object('result', 'ok', 'dry_run', p_dry_run, 'assigned', v_assigned,
                              'remaining', v_remaining, 'rows', v_rows);
end;
$$;

revoke execute on function sm_advisor_loads(), sm_set_advisor_capacity(uuid, int),
    sm_distribute_advisees(int, boolean) from public, anon;
grant execute on function sm_advisor_loads(), sm_set_advisor_capacity(uuid, int),
    sm_distribute_advisees(int, boolean) to authenticated;

-- ============ 3) ملاحظات طلب التسجيل ============

-- الطالب بيقدر يكتب ملاحظة لمرشده وهو بيبعت الطلب
drop function if exists submit_request();
create or replace function submit_request(p_note text default null)
returns text
language plpgsql security definer set search_path = public as $$
declare r registration_requests%rowtype; v_advisor uuid;
begin
    select rr.* into r from registration_requests rr join semesters s on s.id = rr.semester_id
    where rr.student_id = auth.uid() and s.is_current;
    if not found or r.status <> 'draft' then return 'no_draft_request'; end if;
    if not exists (select 1 from enrollments where request_id = r.id and status = 'requested') then
        return 'empty_request';
    end if;

    update registration_requests
    set status = 'pending_advisor', submitted_at = now(),
        student_note = nullif(left(trim(coalesce(p_note, '')), 500), '')
    where id = r.id;
    select advisor_id into v_advisor from students where id = r.student_id;
    if v_advisor is not null then
        perform notify(v_advisor, 'طلب تسجيل جديد', 'فيه طالب بعت طلب تسجيل محتاج مراجعتك.',
                       'New registration request', 'A student sent a registration request that needs your review.');
    end if;
    return 'ok';
end;
$$;
revoke execute on function submit_request(text) from public, anon;
grant execute on function submit_request(text) to authenticated;

-- مواد الطلب (المطلوبة والمعتمدة) ومكانها في خطة برنامج الطالب
create or replace function _request_items(p_request int)
returns table (course_id int, code text, credits int, is_improvement boolean, plan_year int, plan_term int)
language sql stable security definer set search_path = public as $$
    select c.id, c.code, c.credits, e.is_improvement, pc.plan_year::int, pc.plan_term::int
    from enrollments e
    join registration_requests rr on rr.id = e.request_id
    join students st on st.id = rr.student_id
    join sections s on s.id = e.section_id
    join courses c on c.id = s.course_id
    left join program_courses pc on pc.program_id = st.program_id and pc.course_id = c.id
    where e.request_id = p_request and e.status in ('requested', 'enrolled');
$$;
revoke execute on function _request_items(int) from public, anon, authenticated;

-- ملاحظات بتتحسب من الطلب وسجل الطالب، عشان المرشد يقرر وهو شايف الصورة:
--   over_limit (a = الساعات، b = الحد)، below_min (a، b)، improvement / retake (codes)،
--   failed_not_registered (مواد راسب فيها ومطروحة الترم ده ومش في الطلب)،
--   skipped_compulsory (مواد إجبارية من ترم أقدم في الخطة، مطروحة ومتطلباتها مستوفاة ومش في الطلب)،
--   low_gpa (a = المعدل، b = حد الإنذار)، warnings (a = عددها)، may_graduate (a = الساعات المنجزة + الطلب، b = ساعات البرنامج)
create or replace function _request_notes(p_request int)
returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
    r        record;
    v_total  int;
    v_max    int;
    v_gpa    numeric;
    v_limit  numeric;
    v_warn   int;
    v_earned int;
    v_codes  jsonb;
    v_notes  jsonb := '[]';
begin
    select rr.id, rr.student_id, rr.semester_id, st.program_id, pr.total_credits, pr.min_credits_per_term,
           reg.warning_gpa_threshold
    into r
    from registration_requests rr
    join students st on st.id = rr.student_id
    join programs pr on pr.id = st.program_id
    left join regulations reg on reg.id = pr.regulation_id
    where rr.id = p_request;
    if not found then return '[]'; end if;

    v_total := coalesce((select sum(credits) from _request_items(r.id)), 0);
    v_max := max_credits(r.student_id, r.semester_id);
    if v_total > v_max then
        v_notes := v_notes || jsonb_build_object('kind', 'over_limit', 'a', v_total, 'b', v_max);
    end if;
    if r.min_credits_per_term is not null and v_total < r.min_credits_per_term then
        v_notes := v_notes || jsonb_build_object('kind', 'below_min', 'a', v_total, 'b', r.min_credits_per_term);
    end if;

    select jsonb_agg(code order by code) into v_codes from _request_items(r.id) where is_improvement;
    if v_codes is not null then
        v_notes := v_notes || jsonb_build_object('kind', 'improvement', 'codes', v_codes);
    end if;

    select jsonb_agg(i.code order by i.code) into v_codes
    from _request_items(r.id) i join effective_attempts ea on ea.student_id = r.student_id and ea.course_id = i.course_id
    where not ea.is_passing;
    if v_codes is not null then
        v_notes := v_notes || jsonb_build_object('kind', 'retake', 'codes', v_codes);
    end if;

    select jsonb_agg(c.code order by c.code) into v_codes
    from effective_attempts ea
    join courses c on c.id = ea.course_id
    join program_courses pc on pc.program_id = r.program_id and pc.course_id = c.id
    where ea.student_id = r.student_id and not ea.is_passing
      and not exists (select 1 from _request_items(r.id) i where i.course_id = c.id)
      and exists (select 1 from sections s where s.course_id = c.id and s.semester_id = r.semester_id);
    if v_codes is not null then
        v_notes := v_notes || jsonb_build_object('kind', 'failed_not_registered', 'codes', v_codes);
    end if;

    -- إجباري من ترم أقدم من آخر ترم سجل منه، مطروح ومتطلباته مستوفاة، ومش في الطلب
    select jsonb_agg(c.code order by pc.plan_year, pc.plan_term, c.code) into v_codes
    from program_courses pc
    join courses c on c.id = pc.course_id
    where pc.program_id = r.program_id and pc.requirement = 'compulsory' and pc.plan_year is not null
      and array[pc.plan_year::int, pc.plan_term::int]
          < (select max(array[i.plan_year, i.plan_term]) from _request_items(r.id) i where i.plan_year is not null)
      and not exists (select 1 from _request_items(r.id) i where i.course_id = c.id)
      and not has_passed(r.student_id, c.id)
      and not exists (select 1 from effective_attempts ea
                      where ea.student_id = r.student_id and ea.course_id = c.id and not ea.is_passing)
      and exists (select 1 from sections s where s.course_id = c.id and s.semester_id = r.semester_id)
      and not exists (select 1 from course_prerequisites cp
                      where cp.course_id = c.id
                        and (cp.program_id is null or cp.program_id = r.program_id)
                        and not has_passed(r.student_id, cp.prerequisite_id, cp.min_grade));
    if v_codes is not null then
        v_notes := v_notes || jsonb_build_object('kind', 'skipped_compulsory', 'codes', v_codes);
    end if;

    v_gpa := student_gpa(r.student_id);
    v_limit := coalesce(r.warning_gpa_threshold, 2.0);
    if v_gpa is not null and earned_credits(r.student_id) > 0 and v_gpa < v_limit then
        v_notes := v_notes || jsonb_build_object('kind', 'low_gpa', 'a', round(v_gpa, 2), 'b', v_limit);
    end if;

    v_warn := (select count(*) from academic_warnings w where w.student_id = r.student_id);
    if v_warn > 0 then
        v_notes := v_notes || jsonb_build_object('kind', 'warnings', 'a', v_warn);
    end if;

    v_earned := earned_credits(r.student_id);
    if v_total > 0 and v_earned + v_total >= r.total_credits then
        v_notes := v_notes || jsonb_build_object('kind', 'may_graduate', 'a', v_earned + v_total, 'b', r.total_credits);
    end if;

    return v_notes;
end;
$$;
revoke execute on function _request_notes(int) from public, anon, authenticated;

drop function if exists advisor_requests();
create or replace function advisor_requests()
returns table (request_id int, status request_status, submitted_at timestamptz, advisor_note text,
               coordinator_note text, graduation_extra_allowed boolean, student_id uuid, university_code text,
               full_name text, program_name text, gpa numeric, earned_credits int, program_credits int,
               level text, semester jsonb, total_credits int, max_credits int, items jsonb,
               student_note text, notes jsonb)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'advisor' then raise exception 'not_allowed'; end if;
    return query
    select r.id, r.status, r.submitted_at, r.advisor_note, r.coordinator_note, r.graduation_extra_allowed,
           st.id, p.university_code, p.full_name, loc_name(pr.name_ar, pr.name_en),
           student_gpa(st.id), earned_credits(st.id), pr.total_credits, student_level(st.id),
           jsonb_build_object('academic_year', sm.academic_year, 'term', sm.term, 'add_deadline', sm.add_deadline),
           registered_credits(st.id, sm.id), max_credits(st.id, sm.id),
           coalesce((
               select jsonb_agg(jsonb_build_object(
                          'enrollment_id', e.id, 'status', e.status, 'is_improvement', e.is_improvement,
                          'section_id', s.id, 'section_no', s.section_no,
                          'code', c.code, 'title', c.title, 'credits', c.credits,
                          'meetings', coalesce((select jsonb_agg(jsonb_build_object(
                                          'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                                          'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room)
                                        order by m.day_of_week, m.start_time)
                                       from section_meetings m where m.section_id = s.id), '[]'::jsonb))
                      order by c.code)
               from enrollments e
               join sections s on s.id = e.section_id
               join courses c on c.id = s.course_id
               where e.request_id = r.id and e.status in ('requested', 'enrolled', 'rejected')), '[]'::jsonb),
           r.student_note, _request_notes(r.id)
    from registration_requests r
    join students st on st.id = r.student_id
    join profiles p on p.id = st.id
    join programs pr on pr.id = st.program_id
    join semesters sm on sm.id = r.semester_id and sm.is_current
    where st.advisor_id = auth.uid() and r.status <> 'draft'
    order by (r.status = 'pending_advisor') desc, r.submitted_at desc nulls last, p.university_code;
end;
$$;

drop function if exists coordinator_requests();
create or replace function coordinator_requests()
returns table (request_id int, status request_status, submitted_at timestamptz, advisor_name text,
               advisor_note text, coordinator_note text, graduation_extra_allowed boolean, student_id uuid,
               university_code text, full_name text, program_name text, gpa numeric, earned_credits int,
               program_credits int, level text, semester jsonb, total_credits int, max_credits int, items jsonb,
               student_note text, notes jsonb)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (is_operator() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select r.id, r.status, r.submitted_at, adv.full_name, r.advisor_note, r.coordinator_note,
           r.graduation_extra_allowed,
           st.id, p.university_code, p.full_name, loc_name(pr.name_ar, pr.name_en),
           student_gpa(st.id), earned_credits(st.id), pr.total_credits, student_level(st.id),
           jsonb_build_object('academic_year', sm.academic_year, 'term', sm.term, 'add_deadline', sm.add_deadline),
           registered_credits(st.id, sm.id), max_credits(st.id, sm.id),
           coalesce((
               select jsonb_agg(jsonb_build_object(
                          'enrollment_id', e.id, 'status', e.status, 'is_improvement', e.is_improvement,
                          'section_id', s.id, 'section_no', s.section_no,
                          'code', c.code, 'title', c.title, 'credits', c.credits,
                          'meetings', coalesce((select jsonb_agg(jsonb_build_object(
                                          'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                                          'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room)
                                        order by m.day_of_week, m.start_time)
                                       from section_meetings m where m.section_id = s.id), '[]'::jsonb))
                      order by c.code)
               from enrollments e
               join sections s on s.id = e.section_id
               join courses c on c.id = s.course_id
               where e.request_id = r.id and e.status in ('requested', 'enrolled', 'rejected')), '[]'::jsonb),
           r.student_note, _request_notes(r.id)
    from registration_requests r
    join students st on st.id = r.student_id
    join profiles p on p.id = st.id
    join programs pr on pr.id = st.program_id
    join semesters sm on sm.id = r.semester_id and sm.is_current
    left join profiles adv on adv.id = coalesce(r.advisor_id, st.advisor_id)
    where staff_sees_program(st.program_id)
      and (r.status = 'pending_coordinator' or r.coordinator_decided_at is not null)
    order by (r.status = 'pending_coordinator') desc, r.coordinator_decided_at desc nulls last,
             r.submitted_at, p.university_code;
end;
$$;

revoke execute on function advisor_requests(), coordinator_requests() from public, anon;
grant execute on function advisor_requests(), coordinator_requests() to authenticated;
