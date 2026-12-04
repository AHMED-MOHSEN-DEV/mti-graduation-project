-- 50) تصدير التسجيل المعتمد لسيرفر الجامعة الرئيسي
-- admin_export_registrations(p_semester): صف لكل مادة معتمدة (enrolled) أو منسحب منها (withdrawn) في طلبات الفصل
-- المعتمدة نهائيًا، بأعمدة قريبة من أسماء Oracle عشان تتقري هناك. الكنترول (is_operator) بس:
-- الـ IT مبيشوفش بيانات الطلاب الأكاديمية. p_semester = null → الفصل الحالي.

create or replace function public.admin_export_registrations(p_semester integer default null)
returns table (
    student_code    text,
    student_name    text,
    program_code    text,
    regulation_code text,
    academic_year   text,
    term            integer,
    course_code     text,
    course_title    text,
    credits         integer,
    section_no      integer,
    group_name      text,
    is_improvement  boolean,
    status          text,
    advisor_code    text,
    approved_by     text,
    approved_at     timestamptz
)
language plpgsql
stable
security definer
set search_path to 'public'
as $function$
declare
    v_sem int;
begin
    if not is_operator() then
        raise exception 'not_allowed';
    end if;
    v_sem := coalesce(p_semester, (select id from semesters where is_current));

    return query
    select sp.university_code,
           sp.full_name,
           pr.code,
           rg.code,
           se.academic_year,
           case se.term when 'fall' then 1 when 'spring' then 2 else 3 end,
           c.code,
           c.title,
           c.credits::int,
           s.section_no,
           s.group_name,
           e.is_improvement,
           e.status::text,
           ap.university_code,
           cp.university_code,
           r.coordinator_decided_at
      from registration_requests r
      join enrollments e on e.request_id = r.id and e.status in ('enrolled', 'withdrawn')
      join sections s on s.id = e.section_id
      join courses c on c.id = s.course_id
      join semesters se on se.id = r.semester_id
      join profiles sp on sp.id = r.student_id
      join students st on st.id = r.student_id
      left join programs pr on pr.id = st.program_id
      left join regulations rg on rg.id = pr.regulation_id
      left join profiles ap on ap.id = st.advisor_id
      left join profiles cp on cp.id = r.coordinator_id
     where r.semester_id = v_sem and r.status = 'approved'
     order by sp.university_code, c.code;
end;
$function$;

revoke execute on function public.admin_export_registrations(integer) from public, anon;
grant execute on function public.admin_export_registrations(integer) to authenticated;
