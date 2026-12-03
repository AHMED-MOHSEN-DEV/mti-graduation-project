-- 33) كل دور بالصلاحيات اللي محتاجها بس
--
-- 1) الأدمن (العمليات اليومية) ومسئول النظام (الحسابات ونقل البيانات) بقوا منفصلين:
--    is_operator() = الأدمن بس. دوال العمليات اليومية (الاعتماد، الفصول، الشعب والمواعيد، الدرجات، الإنذارات،
--    قوايم الطلاب وخططهم وكشوفهم) بقت بتشيك is_operator() بدل is_admin(). مسئول النظام مبقاش بيعتمد طلبات
--    ولا بيرصد درجات. اللوائح والمواد والخطط والمتطلبات (is_admin()) فضلت للاتنين.
--    is_staff() = الأدمن أو المنسق، و staff_sees_program للأدمن أو المنسق في برامجه.
-- 2) مفيش كتابة مباشرة على الجداول لأي حد (كل الكتابة من الدوال security definer). قبل كده الأدمن كان يقدر
--    يعدّل profiles مباشرة ويغيّر دوره لمسئول نظام. اتشالت سياسات "admin manages ..." وصلاحيات الكتابة.
--    الاستثناءات: notifications.read_at (المستخدم بيعلّم إشعاراته كمقروءة)، و profiles.fcm_token (لاحقًا للـ Push).
-- 3) المنسق بيقرا من الجداول مباشرة صفوف طلاب برامجه بس (staff_sees_student)، مش كل الطلاب.
-- 4) anon ملوش أي صلاحية على الجداول، و TRUNCATE / TRIGGER / REFERENCES اتشالت من authenticated.

create or replace function is_operator()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
    select coalesce(current_user_role() = 'admin', false);
$$;

revoke execute on function is_operator() from public, anon;
grant execute on function is_operator() to authenticated;

-- 1) دوال العمليات اليومية: is_admin() ← is_operator()
do $$
declare
    v_fn  regprocedure;
    v_def text;
begin
    for v_fn in
        select p.oid::regprocedure
        from pg_proc p join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'public'
          and p.proname in (
              'is_staff', 'staff_sees_program', 'staff_sees_course',
              'coordinator_decide', 'coordinator_requests',
              'staff_overview', 'staff_sections', 'staff_warnings', 'record_semester_warnings',
              'admin_save_semester', 'admin_delete_semester',
              'admin_save_section', 'admin_delete_section', 'admin_set_section_meetings',
              'admin_set_grade', 'admin_delete_grade', 'admin_set_semester_grades',
              'admin_list_students', 'admin_student_plan',
              'student_academic_summary', 'student_transcript')
    loop
        v_def := pg_get_functiondef(v_fn);
        if position('is_admin()' in v_def) > 0 then
            execute replace(v_def, 'is_admin()', 'is_operator()');
        end if;
    end loop;
end;
$$;

-- 3) هل الدور الحالي يشوف بيانات الطالب ده من الجداول (أدمن، أو منسق في برنامج الطالب)
create or replace function staff_sees_student(p_student uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
    select is_operator() or (
        current_user_role() = 'coordinator'
        and exists (select 1 from students s where s.id = p_student and staff_sees_program(s.program_id)));
$$;

revoke execute on function staff_sees_student(uuid) from public, anon;
grant execute on function staff_sees_student(uuid) to authenticated;

-- 2) و 4) صلاحيات الجداول
do $$
declare
    v_table text;
begin
    for v_table in
        select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
        where n.nspname = 'public' and c.relkind in ('r', 'v', 'm')
    loop
        execute format('revoke all on table public.%I from anon', v_table);
        execute format('revoke insert, update, delete, truncate, trigger, references on table public.%I from authenticated', v_table);
    end loop;
end;
$$;

grant update (read_at) on notifications to authenticated;
grant update (fcm_token) on profiles to authenticated;

drop policy if exists "admin manages catalog" on course_prerequisites;
drop policy if exists "admin manages catalog" on courses;
drop policy if exists "admin manages catalog" on elective_groups;
drop policy if exists "admin manages catalog" on grade_scale;
drop policy if exists "admin manages catalog" on program_courses;
drop policy if exists "admin manages catalog" on programs;
drop policy if exists "admin manages catalog" on regulations;
drop policy if exists "admin manages catalog" on section_meetings;
drop policy if exists "admin manages catalog" on sections;
drop policy if exists "admin manages catalog" on semesters;
drop policy if exists "admin manages profiles" on profiles;
drop policy if exists "admin manages students" on students;
drop policy if exists "admin records grades" on course_attempts;
drop policy if exists "leave waitlist" on waitlist;

-- القراءة: الطالب نفسه، مرشده، والأدمن أو منسق برنامجه
drop policy if exists "read warnings" on academic_warnings;
create policy "read warnings" on academic_warnings for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or staff_sees_student(student_id));

drop policy if exists "read attempts" on course_attempts;
create policy "read attempts" on course_attempts for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or staff_sees_student(student_id));

drop policy if exists "read enrollments" on enrollments;
create policy "read enrollments" on enrollments for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or staff_sees_student(student_id));

drop policy if exists "read requests" on registration_requests;
create policy "read requests" on registration_requests for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or staff_sees_student(student_id));

drop policy if exists "read waitlist" on waitlist;
create policy "read waitlist" on waitlist for select to authenticated
    using (student_id = auth.uid() or staff_sees_student(student_id));

drop policy if exists "student reads self" on students;
create policy "student reads self" on students for select to authenticated
    using (id = auth.uid() or advisor_id = auth.uid() or staff_sees_student(id));

-- الملفات الشخصية: نفسه، مرشده، طلابه (للمرشد)، والأدمن كل الحسابات (المدرسين للشعب)، والمنسق طلاب برامجه.
-- مسئول النظام بيشوف الحسابات من sm_list_users.
drop policy if exists "own profile" on profiles;
create policy "own profile" on profiles for select to authenticated
    using (id = auth.uid() or is_operator() or is_advisor_of(id) or staff_sees_student(id)
           or exists (select 1 from students s where s.id = auth.uid() and s.advisor_id = profiles.id));
