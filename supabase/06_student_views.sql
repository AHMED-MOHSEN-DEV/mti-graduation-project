-- =====================================================================
-- 06_student_views.sql — functions للعرض في شاشات الطالب
-- كل واحدة بترجع كل اللي الشاشة محتاجاه في request واحد
-- =====================================================================

-- كل السكاشن المتاحة في الترم الحالي من خطة الطالب، ومع كل سكشن:
-- هل يقدر يسجلها (eligibility = null) أو سبب الرفض، ومواعيدها، ومتطلباتها
create or replace function my_offered_sections()
returns table (
    section_id      int,
    course_id       int,
    code            text,
    title           text,
    credits         int,
    kind            course_kind,
    phase           program_phase,
    requirement     requirement_type,
    elective_group  text,
    section_no      int,
    capacity        int,
    enrolled_count  int,
    already_passed  boolean,       -- لو true يبقى التسجيل هيبقى تحسين
    my_status       enrollment_status,  -- null لو مش مسجلها
    on_waitlist     boolean,
    eligibility     text,          -- null = يقدر يسجل، غير كده كود السبب
    meetings        jsonb,         -- [{day, start, end, kind, room}]
    prerequisites   jsonb          -- [{code, title, passed}]
)
language sql stable security definer set search_path = public as $$
    select s.id, c.id, c.code, c.title, c.credits, c.kind, pc.phase, pc.requirement, eg.name,
           s.section_no, s.capacity, s.enrolled_count,
           has_passed(auth.uid(), c.id),
           (select e.status from enrollments e
             where e.section_id = s.id and e.student_id = auth.uid()
               and e.status in ('requested', 'enrolled') limit 1),
           exists (select 1 from waitlist w where w.section_id = s.id and w.student_id = auth.uid()),
           check_eligibility(auth.uid(), s.id),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                        'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room)
                      order by m.day_of_week, m.start_time)
                     from section_meetings m where m.section_id = s.id), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'code', p.code, 'title', p.title,
                        'passed', has_passed(auth.uid(), p.id, cp.min_grade)) order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id), '[]'::jsonb)
    from sections s
    join semesters sm        on sm.id = s.semester_id and sm.is_current
    join courses c           on c.id = s.course_id
    join students st         on st.id = auth.uid()
    join program_courses pc  on pc.program_id = st.program_id and pc.course_id = c.id
    left join elective_groups eg on eg.id = pc.elective_group_id
    order by pc.phase, c.code, s.section_no;
$$;

-- طلب التسجيل الحالي + المواد اللي فيه + الساعات، في JSON واحد
-- {request: {...} | null, items: [...], total_credits, max_credits, semester: {...}}
create or replace function my_registration()
returns jsonb
language sql stable security definer set search_path = public as $$
    with sem as (select * from semesters where is_current),
         req as (select r.* from registration_requests r join sem on sem.id = r.semester_id
                 where r.student_id = auth.uid())
    select jsonb_build_object(
        'semester', (select jsonb_build_object(
                        'id', id, 'academic_year', academic_year, 'term', term,
                        'starts_on', starts_on, 'registration_opens', registration_opens,
                        'late_registration_end', late_registration_end, 'add_deadline', add_deadline,
                        'drop_deadline', drop_deadline, 'withdraw_deadline', withdraw_deadline) from sem),
        'request', (select jsonb_build_object(
                        'id', id, 'status', status, 'submitted_at', submitted_at,
                        'advisor_note', advisor_note, 'advisor_decided_at', advisor_decided_at,
                        'coordinator_note', coordinator_note, 'coordinator_decided_at', coordinator_decided_at,
                        'graduation_extra_allowed', graduation_extra_allowed) from req),
        'items', coalesce((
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
            join req on req.id = e.request_id
            join sections s on s.id = e.section_id
            join courses c on c.id = s.course_id
            where e.status in ('requested', 'enrolled')), '[]'::jsonb),
        'total_credits', (select registered_credits(auth.uid(), id) from sem),
        'max_credits',   (select max_credits(auth.uid(), id) from sem)
    );
$$;

grant execute on function my_offered_sections(), my_registration() to authenticated;
