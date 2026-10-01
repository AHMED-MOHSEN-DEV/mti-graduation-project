-- =====================================================================
-- 19_staff_operations.sql — شاشات المنسق ومدير النظام وعضو هيئة التدريس
--
-- المنسق والأدمن (is_admin) : طلبات الاعتماد النهائي، نظرة عامة، الشعب والسعة، الإنذارات
-- الأدمن                    : إدارة الفصول الدراسية والشعب والمواعيد وتعيين المدرسين
-- عضو هيئة التدريس          : شعبه وكشف الطلاب المسجلين فيها ورصد درجاتهم
-- الاعتماد نفسه من coordinator_decide الموجودة من 02.
-- =====================================================================

-- ---------- المنسق: طلبات الاعتماد ----------
-- الطلبات اللي مستنية اعتماده، وكمان اللي قرر فيها هو (اعتمد أو رفض) في الفصل الحالي
create or replace function coordinator_requests()
returns table (
    request_id               int,
    status                   request_status,
    submitted_at             timestamptz,
    advisor_name             text,
    advisor_note             text,
    coordinator_note         text,
    graduation_extra_allowed boolean,
    student_id               uuid,
    university_code          text,
    full_name                text,
    program_name             text,
    gpa                      numeric,
    earned_credits           int,
    program_credits          int,
    level                    text,
    semester                 jsonb,
    total_credits            int,
    max_credits              int,
    items                    jsonb
)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (is_admin() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select r.id, r.status, r.submitted_at, adv.full_name, r.advisor_note, r.coordinator_note,
           r.graduation_extra_allowed,
           st.id, p.university_code, p.full_name, pr.name_ar,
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
               where e.request_id = r.id and e.status in ('requested', 'enrolled', 'rejected')), '[]'::jsonb)
    from registration_requests r
    join students st on st.id = r.student_id
    join profiles p on p.id = st.id
    join programs pr on pr.id = st.program_id
    join semesters sm on sm.id = r.semester_id and sm.is_current
    left join profiles adv on adv.id = coalesce(r.advisor_id, st.advisor_id)
    where r.status = 'pending_coordinator' or r.coordinator_decided_at is not null
    order by (r.status = 'pending_coordinator') desc, r.coordinator_decided_at desc nulls last,
             r.submitted_at, p.university_code;
end;
$$;

-- ---------- المنسق والأدمن: نظرة عامة ----------
create or replace function staff_overview()
returns jsonb
language plpgsql stable security definer set search_path = public as $$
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
            'pending_advisor',     (select count(*) from registration_requests where semester_id = v_sem.id and status = 'pending_advisor'),
            'pending_coordinator', (select count(*) from registration_requests where semester_id = v_sem.id and status = 'pending_coordinator'),
            'approved',            (select count(*) from registration_requests where semester_id = v_sem.id and status = 'approved'),
            'rejected',            (select count(*) from registration_requests where semester_id = v_sem.id and status = 'rejected'),
            'draft',               (select count(*) from registration_requests where semester_id = v_sem.id and status = 'draft')),
        'students', jsonb_build_object(
            'total',  (select count(*) from students),
            'active', (select count(*) from students where status = 'active')),
        'sections', jsonb_build_object(
            'total',  (select count(*) from sections where semester_id = v_sem.id),
            'full',   (select count(*) from sections where semester_id = v_sem.id and enrolled_count >= capacity),
            'nearly_full', (select count(*) from sections where semester_id = v_sem.id
                            and enrolled_count < capacity and enrolled_count * 10 >= capacity * 9)),
        'waitlist', (select count(*) from waitlist w join sections s on s.id = w.section_id where s.semester_id = v_sem.id),
        'warnings', (select count(*) from academic_warnings where semester_id = v_sem.id));
end;
$$;

-- ---------- المنسق والأدمن: الشعب والسعة ----------
-- p_semester = null → الفصل الحالي
create or replace function staff_sections(p_semester int default null)
returns table (
    section_id      int,
    semester_id     int,
    course_id       int,
    code            text,
    title           text,
    credits         int,
    section_no      int,
    instructor_id   uuid,
    instructor_name text,
    capacity        int,
    enrolled_count  int,
    confirmed_count bigint,
    waitlist_count  bigint,
    meetings        jsonb
)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (is_admin() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select s.id, s.semester_id, c.id, c.code, c.title, c.credits, s.section_no,
           s.instructor_id, ins.full_name, s.capacity, s.enrolled_count,
           (select count(*) from enrollments e where e.section_id = s.id and e.status = 'enrolled'),
           (select count(*) from waitlist w where w.section_id = s.id),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                        'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room)
                      order by m.day_of_week, m.start_time)
                     from section_meetings m where m.section_id = s.id), '[]'::jsonb)
    from sections s
    join courses c on c.id = s.course_id
    left join profiles ins on ins.id = s.instructor_id
    where s.semester_id = coalesce(p_semester, (select id from semesters where is_current))
    order by c.code, s.section_no;
end;
$$;

-- ---------- المنسق والأدمن: الإنذارات الأكاديمية ----------
create or replace function staff_warnings(p_semester int default null)
returns table (
    student_id      uuid,
    university_code text,
    full_name       text,
    program_name    text,
    academic_year   text,
    term            term_type,
    semester_gpa    numeric,
    created_at      timestamptz
)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (is_admin() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select w.student_id, p.university_code, p.full_name, pr.name_ar, sm.academic_year, sm.term,
           w.semester_gpa, w.created_at
    from academic_warnings w
    join profiles p on p.id = w.student_id
    join students st on st.id = w.student_id
    join programs pr on pr.id = st.program_id
    join semesters sm on sm.id = w.semester_id
    where p_semester is null or w.semester_id = p_semester
    order by sm.starts_on desc, p.university_code;
end;
$$;

-- ---------- الأدمن: الفصول الدراسية ----------
-- الأكواد: ok / not_allowed / invalid_semester / invalid_dates / semester_exists / not_found
-- الترتيب المطلوب: فتح التسجيل ≤ بداية الدراسة ≤ آخر الإضافة ≤ آخر الحذف ≤ آخر الانسحاب ≤ نهاية الفصل،
-- والتسجيل المتأخر بين فتح التسجيل وآخر الإضافة
create or replace function admin_save_semester(
    p_id int, p_year text, p_term text, p_starts_on date, p_ends_on date,
    p_registration_opens date, p_late_registration_end date, p_add_deadline date,
    p_drop_deadline date, p_withdraw_deadline date, p_is_current boolean)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_year   text := trim(coalesce(p_year, ''));
    v_term   text := lower(trim(coalesce(p_term, '')));
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_admin() then v_result := 'not_allowed';
    elsif v_year !~ '^\d{4}/\d{4}$' then v_result := 'invalid_semester';
    elsif split_part(v_year, '/', 2)::int <> split_part(v_year, '/', 1)::int + 1 then v_result := 'invalid_semester';
    elsif v_term not in ('fall', 'spring', 'summer') then v_result := 'invalid_semester';
    elsif p_starts_on is null or p_ends_on is null or p_registration_opens is null
          or p_late_registration_end is null or p_add_deadline is null
          or p_drop_deadline is null or p_withdraw_deadline is null then v_result := 'invalid_dates';
    elsif not (p_registration_opens <= p_starts_on and p_starts_on <= p_add_deadline
               and p_add_deadline <= p_drop_deadline and p_drop_deadline <= p_withdraw_deadline
               and p_withdraw_deadline <= p_ends_on
               and p_registration_opens <= p_late_registration_end
               and p_late_registration_end <= p_add_deadline) then v_result := 'invalid_dates';
    elsif exists (select 1 from semesters where academic_year = v_year and term = v_term::term_type
                  and id is distinct from p_id) then v_result := 'semester_exists';
    elsif p_id is not null and not exists (select 1 from semesters where id = p_id) then v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if coalesce(p_is_current, false) then
            update semesters set is_current = false where is_current and id is distinct from p_id;
        end if;
        if p_id is null then
            insert into semesters (academic_year, term, starts_on, ends_on, registration_opens,
                                   late_registration_end, add_deadline, drop_deadline, withdraw_deadline, is_current)
            values (v_year, v_term::term_type, p_starts_on, p_ends_on, p_registration_opens,
                    p_late_registration_end, p_add_deadline, p_drop_deadline, p_withdraw_deadline,
                    coalesce(p_is_current, false))
            returning id into v_id;
        else
            update semesters set academic_year = v_year, term = v_term::term_type, starts_on = p_starts_on,
                   ends_on = p_ends_on, registration_opens = p_registration_opens,
                   late_registration_end = p_late_registration_end, add_deadline = p_add_deadline,
                   drop_deadline = p_drop_deadline, withdraw_deadline = p_withdraw_deadline,
                   is_current = coalesce(p_is_current, false)
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- الأكواد: ok / not_allowed / not_found / in_use (عليه شعب أو طلبات أو درجات)
create or replace function admin_delete_semester(p_id int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if not exists (select 1 from semesters where id = p_id) then return 'not_found'; end if;
    if exists (select 1 from sections where semester_id = p_id)
       or exists (select 1 from registration_requests where semester_id = p_id)
       or exists (select 1 from course_attempts where semester_id = p_id)
       or exists (select 1 from academic_warnings where semester_id = p_id)
       or exists (select 1 from students where admission_semester = p_id) then
        return 'in_use';
    end if;
    delete from semesters where id = p_id;
    return 'ok';
end;
$$;

-- ---------- الأدمن: الشعب ----------
-- الأكواد: ok / not_allowed / not_found / semester_not_found / course_not_found / instructor_not_found /
--          invalid_value / section_exists / capacity_below_enrolled
create or replace function admin_save_section(
    p_id int, p_semester int, p_course int, p_section_no int, p_capacity int, p_instructor uuid)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_result text := 'ok';
    v_id     int  := p_id;
    v_enrolled int;
begin
    if not is_admin() then v_result := 'not_allowed';
    elsif not exists (select 1 from semesters where id = p_semester) then v_result := 'semester_not_found';
    elsif not exists (select 1 from courses where id = p_course) then v_result := 'course_not_found';
    elsif p_section_no is null or p_section_no < 1 or p_capacity is null or p_capacity < 1 then v_result := 'invalid_value';
    elsif p_instructor is not null and not exists (select 1 from profiles where id = p_instructor and role = 'instructor') then
        v_result := 'instructor_not_found';
    elsif exists (select 1 from sections where course_id = p_course and semester_id = p_semester
                  and section_no = p_section_no and id is distinct from p_id) then v_result := 'section_exists';
    elsif p_id is not null and not exists (select 1 from sections where id = p_id) then v_result := 'not_found';
    end if;

    if v_result = 'ok' and p_id is not null then
        select enrolled_count into v_enrolled from sections where id = p_id;
        if p_capacity < v_enrolled then v_result := 'capacity_below_enrolled'; end if;
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into sections (course_id, semester_id, section_no, instructor_id, capacity)
            values (p_course, p_semester, p_section_no, p_instructor, p_capacity)
            returning id into v_id;
        else
            update sections set course_id = p_course, semester_id = p_semester, section_no = p_section_no,
                   instructor_id = p_instructor, capacity = p_capacity
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

-- الأكواد: ok / not_allowed / not_found / has_enrollments (فيها طلاب أو درجات)
create or replace function admin_delete_section(p_id int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if not exists (select 1 from sections where id = p_id) then return 'not_found'; end if;
    if exists (select 1 from enrollments where section_id = p_id and status in ('requested', 'enrolled'))
       or exists (select 1 from course_attempts a join enrollments e on e.id = a.enrollment_id
                  where e.section_id = p_id) then
        return 'has_enrollments';
    end if;
    delete from sections where id = p_id;
    return 'ok';
end;
$$;

-- بيستبدل كل مواعيد الشعبة بالمواعيد الجديدة: [{day: 0-6 (0 = الأحد), start: "09:00", end: "10:40", kind, room}]
-- الأكواد: ok / not_allowed / not_found / invalid_meeting / instructor_conflict / room_conflict
-- التعارض بيتشيك مع باقي شعب نفس الفصل (نفس المدرس، أو نفس القاعة)
create or replace function admin_set_section_meetings(p_section int, p_meetings jsonb)
returns text language plpgsql security definer set search_path = public as $$
declare
    v_sec    sections%rowtype;
    m        jsonb;
    v_day    int;
    v_start  time;
    v_end    time;
    v_kind   text;
    v_room   text;
begin
    if not is_admin() then return 'not_allowed'; end if;
    select * into v_sec from sections where id = p_section;
    if not found then return 'not_found'; end if;
    if jsonb_typeof(p_meetings) is distinct from 'array' then return 'invalid_meeting'; end if;

    delete from section_meetings where section_id = p_section;

    for m in select * from jsonb_array_elements(p_meetings) loop
        begin
            v_day := (m->>'day')::int;
            v_start := (m->>'start')::time;
            v_end := (m->>'end')::time;
            v_kind := coalesce(nullif(m->>'kind', ''), 'lecture');
            v_room := nullif(trim(coalesce(m->>'room', '')), '');
            if v_day not between 0 and 6 or v_end <= v_start
               or v_kind not in ('lecture', 'tutorial', 'lab') then
                raise exception 'invalid_meeting';
            end if;
        exception when others then
            raise exception 'invalid_meeting';
        end;

        -- ميعادين في نفس الشعبة مينفعش يتداخلوا
        if exists (select 1 from section_meetings x where x.section_id = p_section and x.day_of_week = v_day
                   and x.start_time < v_end and v_start < x.end_time) then
            raise exception 'invalid_meeting';
        end if;
        if v_sec.instructor_id is not null and exists (
            select 1 from section_meetings x join sections s on s.id = x.section_id
            where s.semester_id = v_sec.semester_id and s.instructor_id = v_sec.instructor_id
              and s.id <> p_section and x.day_of_week = v_day
              and x.start_time < v_end and v_start < x.end_time) then
            raise exception 'instructor_conflict';
        end if;
        if v_room is not null and exists (
            select 1 from section_meetings x join sections s on s.id = x.section_id
            where s.semester_id = v_sec.semester_id and s.id <> p_section and lower(x.room) = lower(v_room)
              and x.day_of_week = v_day and x.start_time < v_end and v_start < x.end_time) then
            raise exception 'room_conflict';
        end if;

        insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room)
        values (p_section, v_day, v_start, v_end, v_kind::meeting_kind, v_room);
    end loop;
    return 'ok';
exception when others then
    -- أي رفض بيرجّع المواعيد القديمة (الـ delete فوق بيتلغي مع الـ subtransaction)
    if sqlerrm in ('invalid_meeting', 'instructor_conflict', 'room_conflict') then return sqlerrm; end if;
    raise;
end;
$$;

-- ---------- عضو هيئة التدريس ----------
-- شعبه في الفصل الحالي
create or replace function instructor_sections()
returns table (
    section_id      int,
    course_id       int,
    code            text,
    title           text,
    credits         int,
    section_no      int,
    capacity        int,
    enrolled_count  int,
    confirmed_count bigint,
    semester        jsonb,
    meetings        jsonb
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'instructor' then raise exception 'not_allowed'; end if;
    return query
    select s.id, c.id, c.code, c.title, c.credits, s.section_no, s.capacity, s.enrolled_count,
           (select count(*) from enrollments e where e.section_id = s.id and e.status = 'enrolled'),
           jsonb_build_object('academic_year', sm.academic_year, 'term', sm.term),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                        'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room)
                      order by m.day_of_week, m.start_time)
                     from section_meetings m where m.section_id = s.id), '[]'::jsonb)
    from sections s
    join courses c on c.id = s.course_id
    join semesters sm on sm.id = s.semester_id and sm.is_current
    where s.instructor_id = auth.uid()
    order by c.code, s.section_no;
end;
$$;

-- الطلاب المعتمد تسجيلهم في شعبة من شعبه، ودرجة كل واحد لحد دلوقتي (null = لسه مترصدتش)
create or replace function instructor_roster(p_section int)
returns table (
    student_id      uuid,
    university_code text,
    full_name       text,
    is_improvement  boolean,
    grade           text
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'instructor' then raise exception 'not_allowed'; end if;
    if not exists (select 1 from sections s join semesters sm on sm.id = s.semester_id and sm.is_current
                   where s.id = p_section and s.instructor_id = auth.uid()) then
        raise exception 'not_allowed';
    end if;
    return query
    select e.student_id, p.university_code, p.full_name, e.is_improvement, a.grade
    from enrollments e
    join profiles p on p.id = e.student_id
    left join course_attempts a on a.enrollment_id = e.id
    where e.section_id = p_section and e.status = 'enrolled'
    order by p.university_code;
end;
$$;

-- رصد درجة طالب في شعبته. null = مسح الدرجة. W محجوزة للسيستم (الانسحاب).
-- الأكواد: ok / not_allowed / not_found (الطالب مش مسجل في الشعبة) / invalid_grade
create or replace function instructor_set_grade(p_section int, p_student uuid, p_grade text)
returns text language plpgsql security definer set search_path = public as $$
declare
    v_enrollment int;
    v_code       text;
begin
    if current_user_role() is distinct from 'instructor' then return 'not_allowed'; end if;
    if not exists (select 1 from sections s join semesters sm on sm.id = s.semester_id and sm.is_current
                   where s.id = p_section and s.instructor_id = auth.uid()) then
        return 'not_allowed';
    end if;
    if p_grade is not null and (p_grade = 'W' or not exists (select 1 from grade_scale where letter = p_grade)) then
        return 'invalid_grade';
    end if;

    select e.id into v_enrollment from enrollments e
    where e.section_id = p_section and e.student_id = p_student and e.status = 'enrolled';
    if not found then return 'not_found'; end if;

    update course_attempts set grade = p_grade where enrollment_id = v_enrollment;
    if not found then return 'not_found'; end if;

    if p_grade is not null then
        select c.code into v_code from sections s join courses c on c.id = s.course_id where s.id = p_section;
        perform notify(p_student, 'تم رصد درجة', 'تم رصد تقدير ' || p_grade || ' في مادة ' || v_code || '.');
    end if;
    return 'ok';
end;
$$;

-- ---------- الصلاحيات ----------
grant execute on function coordinator_requests(), staff_overview(), staff_sections(int), staff_warnings(int),
    admin_save_semester(int, text, text, date, date, date, date, date, date, date, boolean),
    admin_delete_semester(int), admin_save_section(int, int, int, int, int, uuid),
    admin_delete_section(int), admin_set_section_meetings(int, jsonb),
    instructor_sections(), instructor_roster(int), instructor_set_grade(int, uuid, text)
    to authenticated;
revoke execute on function coordinator_requests(), staff_overview(), staff_sections(int), staff_warnings(int),
    admin_save_semester(int, text, text, date, date, date, date, date, date, date, boolean),
    admin_delete_semester(int), admin_save_section(int, int, int, int, int, uuid),
    admin_delete_section(int), admin_set_section_meetings(int, jsonb),
    instructor_sections(), instructor_roster(int), instructor_set_grade(int, uuid, text)
    from public, anon;
