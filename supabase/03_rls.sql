-- =====================================================================
-- 03_rls.sql — Row Level Security
-- القاعدة: القراءة حسب الدور، والكتابة على بيانات التسجيل بتحصل بس
-- من خلال الـ functions في 02 (security definer) عشان القواعد متتخطاش
-- =====================================================================

-- هل المستخدم الحالي مرشد الطالب ده؟
create or replace function is_advisor_of(p_student uuid)
returns boolean language sql stable security definer set search_path = public as $$
    select exists (select 1 from students where id = p_student and advisor_id = auth.uid());
$$;

create or replace function is_staff()
returns boolean language sql stable security definer set search_path = public as $$
    select current_user_role() in ('coordinator', 'admin');
$$;

do $$
declare t text;
begin
    foreach t in array array[
        'profiles', 'programs', 'courses', 'elective_groups', 'program_courses',
        'course_prerequisites', 'grade_scale', 'students', 'semesters', 'sections',
        'section_meetings', 'registration_requests', 'enrollments', 'waitlist',
        'course_attempts', 'academic_warnings', 'notifications'
    ] loop
        execute format('alter table %I enable row level security', t);
    end loop;
end $$;

-- ---------- بيانات الكتالوج: أي مستخدم مسجل دخول يقراها، والأدمن بس يعدلها ----------
do $$
declare t text;
begin
    foreach t in array array[
        'programs', 'courses', 'elective_groups', 'program_courses',
        'course_prerequisites', 'grade_scale', 'semesters', 'sections', 'section_meetings'
    ] loop
        execute format('create policy "read catalog" on %I for select to authenticated using (true)', t);
        execute format('create policy "admin manages catalog" on %I for all to authenticated
                        using (current_user_role() = ''admin'') with check (current_user_role() = ''admin'')', t);
    end loop;
end $$;

-- ---------- profiles ----------
create policy "own profile" on profiles for select to authenticated
    using (id = auth.uid() or is_staff() or is_advisor_of(id)
           or exists (select 1 from students s where s.id = auth.uid() and s.advisor_id = profiles.id));
create policy "update own profile" on profiles for update to authenticated
    using (id = auth.uid())
    with check (id = auth.uid() and role = current_user_role());
create policy "admin manages profiles" on profiles for all to authenticated
    using (current_user_role() = 'admin') with check (current_user_role() = 'admin');

-- ---------- students ----------
create policy "student reads self" on students for select to authenticated
    using (id = auth.uid() or advisor_id = auth.uid() or is_staff());
create policy "admin manages students" on students for all to authenticated
    using (current_user_role() = 'admin') with check (current_user_role() = 'admin');

-- ---------- بيانات التسجيل والسجل: قراءة بس — الكتابة من خلال الـ functions ----------
create policy "read requests" on registration_requests for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or is_staff());

create policy "read enrollments" on enrollments for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or is_staff());

create policy "read waitlist" on waitlist for select to authenticated
    using (student_id = auth.uid() or is_staff());
create policy "leave waitlist" on waitlist for delete to authenticated
    using (student_id = auth.uid());

create policy "read attempts" on course_attempts for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or is_staff());
-- رصد الدرجات: الأدمن (أو ممكن تضيف الدكتور لمادته بعدين)
create policy "admin records grades" on course_attempts for update to authenticated
    using (current_user_role() = 'admin') with check (current_user_role() = 'admin');

create policy "read warnings" on academic_warnings for select to authenticated
    using (student_id = auth.uid() or is_advisor_of(student_id) or is_staff());

-- ---------- الإشعارات ----------
create policy "own notifications" on notifications for select to authenticated
    using (user_id = auth.uid());
create policy "mark read" on notifications for update to authenticated
    using (user_id = auth.uid()) with check (user_id = auth.uid());
