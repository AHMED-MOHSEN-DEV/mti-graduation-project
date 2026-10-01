-- =====================================================================
-- 18_advisor_views.sql — شاشات المرشد الأكاديمي
-- المرشد بيشوف طلاب هو مسؤول عنهم بس (students.advisor_id)، والقرار نفسه
-- بيمشي من advisor_decide / allow_graduation_extra الموجودين من 02.
-- =====================================================================

-- طلبات التسجيل المرسلة (مش المسودات) من طلاب المرشد في الفصل الحالي،
-- ومع كل طلب: الطالب وملخصه الأكاديمي، والمواد والمواعيد، والساعات من الحد الأقصى
create or replace function advisor_requests()
returns table (
    request_id               int,
    status                   request_status,
    submitted_at             timestamptz,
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
    semester                 jsonb,    -- {academic_year, term, add_deadline}
    total_credits            int,
    max_credits              int,
    items                    jsonb     -- [{enrollment_id, status, is_improvement, section_no, code, title, credits, meetings}]
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'advisor' then raise exception 'not_allowed'; end if;
    return query
    select r.id, r.status, r.submitted_at, r.advisor_note, r.coordinator_note, r.graduation_extra_allowed,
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
    where st.advisor_id = auth.uid() and r.status <> 'draft'
    order by (r.status = 'pending_advisor') desc, r.submitted_at desc nulls last, p.university_code;
end;
$$;

-- طلاب المرشد ومعاهم ملخصهم وحالة طلب الفصل الحالي وعدد الإنذارات الأكاديمية
create or replace function advisor_students()
returns table (
    student_id       uuid,
    university_code  text,
    full_name        text,
    program_name     text,
    status           text,
    gpa              numeric,
    earned_credits   int,
    program_credits  int,
    level            text,
    request_status   request_status,
    warnings_count   bigint
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'advisor' then raise exception 'not_allowed'; end if;
    return query
    select st.id, p.university_code, p.full_name, pr.name_ar, st.status,
           student_gpa(st.id), earned_credits(st.id), pr.total_credits, student_level(st.id),
           (select r.status from registration_requests r
              join semesters sm on sm.id = r.semester_id and sm.is_current
             where r.student_id = st.id),
           (select count(*) from academic_warnings w where w.student_id = st.id)
    from students st
    join profiles p on p.id = st.id
    join programs pr on pr.id = st.program_id
    where st.advisor_id = auth.uid()
    order by p.university_code;
end;
$$;

grant execute on function advisor_requests(), advisor_students() to authenticated;
revoke execute on function advisor_requests(), advisor_students() from public, anon;
