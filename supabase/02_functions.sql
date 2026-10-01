-- =====================================================================
-- 02_functions.sql — قواعد اللائحة كـ functions جوه قاعدة البيانات
-- التطبيق بيناديها بـ supabase.rpc('function_name', params: {...})
-- كل function بتعرف المستخدم من auth.uid() فمحدش يقدر يسجل باسم حد تاني
-- =====================================================================

-- ---------- مساعدات عامة ----------
create or replace function current_user_role()
returns user_role language sql stable security definer set search_path = public as $$
    select role from profiles where id = auth.uid();
$$;

create or replace function notify(p_user uuid, p_title text, p_body text)
returns void language sql security definer set search_path = public as $$
    insert into notifications (user_id, title, body) values (p_user, p_title, p_body);
$$;

-- ---------- السجل الأكاديمي والمعدل (مواد 16 و 21) ----------
-- المحاولة المحسوبة لكل مادة:
--   لو نجح ولو مرة → أعلى تقدير نجاح (التحسين بياخد الأعلى)
--   لو ماينجحش لسه → آخر محاولة (الرسوب ثم الإعادة بياخد تقدير الإعادة)
--   I و W مش بيتحسبوا خالص
create or replace view effective_attempts with (security_invoker = true) as
select distinct on (a.student_id, a.course_id)
       a.student_id, a.course_id, a.semester_id, a.grade,
       g.points, g.is_passing,
       (g.counts_in_gpa and c.counts_in_gpa and c.credits > 0) as in_gpa,
       c.credits, c.kind
from course_attempts a
join grade_scale g on g.letter = a.grade
join courses     c on c.id = a.course_id
join semesters   s on s.id = a.semester_id
where g.is_passing or g.counts_in_gpa
order by a.student_id, a.course_id,
         g.is_passing desc,
         case when g.is_passing then g.points end desc nulls last,
         s.starts_on desc;

create or replace function student_gpa(p_student uuid)
returns numeric language sql stable security definer set search_path = public as $$
    select round(sum(points * credits) / nullif(sum(credits), 0), 2)
    from effective_attempts
    where student_id = p_student and in_gpa;
$$;

-- المعدل الفصلي: كل مقررات الفصل (مادة 21)
create or replace function semester_gpa(p_student uuid, p_semester int)
returns numeric language sql stable security definer set search_path = public as $$
    select round(sum(g.points * c.credits) / nullif(sum(c.credits), 0), 2)
    from course_attempts a
    join grade_scale g on g.letter = a.grade
    join courses     c on c.id = a.course_id
    where a.student_id = p_student and a.semester_id = p_semester
      and g.counts_in_gpa and c.counts_in_gpa and c.credits > 0;
$$;

-- الساعات المجتازة المحسوبة للدرجة (التدريب الصيفي خارجها — مادة 10)
create or replace function earned_credits(p_student uuid)
returns int language sql stable security definer set search_path = public as $$
    select coalesce(sum(credits), 0)::int
    from effective_attempts
    where student_id = p_student and is_passing and kind <> 'training';
$$;

-- المستوى الدراسي حسب نسبة الساعات المجتازة (مادة 6)
create or replace function student_level(p_student uuid)
returns text language sql stable security definer set search_path = public as $$
    select case
        when pct <= 20 then 'Freshman'
        when pct <= 40 then 'Sophomore'
        when pct <= 60 then 'Junior'
        when pct <= 80 then 'Senior 1'
        else 'Senior 2' end
    from (
        select earned_credits(s.id) * 100.0 / p.total_credits as pct
        from students s join programs p on p.id = s.program_id
        where s.id = p_student
    ) x;
$$;

create or replace function has_passed(p_student uuid, p_course int, p_min_grade text default 'D')
returns boolean language sql stable security definer set search_path = public as $$
    select exists (
        select 1
        from course_attempts a
        join grade_scale g on g.letter = a.grade
        where a.student_id = p_student and a.course_id = p_course and g.is_passing
          and (g.points is null
               or g.points >= (select points from grade_scale where letter = p_min_grade))
    );
$$;

-- الحد الأقصى للساعات (مادة 9): الصيف 9، معدل ≥ 3.0 → 21، غير ذلك 18
-- الطالب الجديد (معندوش معدل) بياخد 18
create or replace function max_credits(p_student uuid, p_semester int)
returns int language sql stable security definer set search_path = public as $$
    select case
        when (select term from semesters where id = p_semester) = 'summer' then 9
        when coalesce(student_gpa(p_student), 0) >= 3.0 then 21
        else 18 end;
$$;

create or replace function registered_credits(p_student uuid, p_semester int)
returns int language sql stable security definer set search_path = public as $$
    select coalesce(sum(c.credits), 0)::int
    from enrollments e
    join sections s on s.id = e.section_id
    join courses  c on c.id = s.course_id
    where e.student_id = p_student and s.semester_id = p_semester
      and e.status in ('requested', 'enrolled');
$$;

-- ---------- فحص الأهلية: null = مسموح، غير كده كود السبب ----------
create or replace function check_eligibility(p_student uuid, p_section int)
returns text language plpgsql stable security definer set search_path = public as $$
declare
    v_sec     sections%rowtype;
    v_course  courses%rowtype;
    v_sem     semesters%rowtype;
    v_current int;
    v_max     int;
    v_extra   boolean;
begin
    select * into v_sec from sections where id = p_section;
    if not found then return 'section_not_found'; end if;
    select * into v_course from courses   where id = v_sec.course_id;
    select * into v_sem    from semesters where id = v_sec.semester_id;

    -- فترة التسجيل: من فتح التسجيل لحد نهاية فترة الإضافة (مواد 7 و 13)
    if not v_sem.is_current or current_date not between v_sem.registration_opens and v_sem.add_deadline then
        return 'registration_closed';
    end if;

    if not exists (select 1 from students where id = p_student and status = 'active') then
        return 'student_not_active';
    end if;

    -- المادة لازم تكون في خطة برنامج الطالب
    if not exists (select 1 from program_courses pc join students st on st.program_id = pc.program_id
                   where st.id = p_student and pc.course_id = v_course.id) then
        return 'not_in_study_plan';
    end if;

    -- مسجل نفس المادة بالفعل في الفصل ده
    if exists (select 1 from enrollments e join sections s on s.id = e.section_id
               where e.student_id = p_student and s.course_id = v_course.id
                 and s.semester_id = v_sem.id and e.status in ('requested', 'enrolled')) then
        return 'already_registered';
    end if;

    -- المتطلبات السابقة (مادة 9-ج)
    if exists (select 1 from course_prerequisites pr
               where pr.course_id = v_course.id
                 and not has_passed(p_student, pr.prerequisite_id, pr.min_grade)) then
        return 'prerequisites_not_met';
    end if;

    -- مشروع التخرج ممنوع في الصيف (مادة 9-ث)
    if v_course.kind = 'project' and v_sem.term = 'summer' then
        return 'project_not_in_summer';
    end if;

    -- الحد الأقصى للساعات + استثناء مادة واحدة للتخرج (مادة 9-أ،ب،ت)
    v_current := registered_credits(p_student, v_sem.id);
    v_max     := max_credits(p_student, v_sem.id);
    if v_current + v_course.credits > v_max then
        select graduation_extra_allowed into v_extra
        from registration_requests where student_id = p_student and semester_id = v_sem.id;
        if not (coalesce(v_extra, false) and v_current <= v_max) then
            return 'credit_limit_exceeded';
        end if;
    end if;

    -- تعارض المواعيد
    if exists (
        select 1
        from section_meetings m1
        join section_meetings m2 on m2.day_of_week = m1.day_of_week
                                and m1.start_time < m2.end_time and m2.start_time < m1.end_time
        join enrollments e on e.section_id = m2.section_id
        join sections s2   on s2.id = e.section_id
        where m1.section_id = p_section and e.student_id = p_student
          and s2.semester_id = v_sem.id and e.status in ('requested', 'enrolled')
    ) then
        return 'time_conflict';
    end if;

    if v_sec.enrolled_count >= v_sec.capacity then
        return 'section_full';
    end if;

    return null;
end;
$$;

-- ---------- إضافة مادة لطلب التسجيل ----------
create or replace function _add_course(p_student uuid, p_section int)
returns text language plpgsql security definer set search_path = public as $$
declare
    v_sec     sections%rowtype;
    v_reason  text;
    v_request registration_requests%rowtype;
begin
    -- قفل صف السكشن: لو طالبين بيسجلوا آخر مكان في نفس اللحظة، واحد بس ياخده
    select * into v_sec from sections where id = p_section for update;
    if not found then return 'section_not_found'; end if;

    v_reason := check_eligibility(p_student, p_section);
    if v_reason is not null then return v_reason; end if;

    insert into registration_requests (student_id, semester_id)
    values (p_student, v_sec.semester_id)
    on conflict (student_id, semester_id) do nothing;

    select * into v_request from registration_requests
    where student_id = p_student and semester_id = v_sec.semester_id;

    -- أي إضافة بترجع الطلب لمسودة لازم تتبعت تاني للمرشد
    update registration_requests set status = 'draft' where id = v_request.id;

    insert into enrollments (request_id, student_id, section_id, is_improvement)
    values (v_request.id, p_student, p_section, has_passed(p_student, v_sec.course_id));

    update sections set enrolled_count = enrolled_count + 1 where id = p_section;
    return 'ok';
end;
$$;

create or replace function add_course(p_section int)
returns text language sql security definer set search_path = public as $$
    select _add_course(auth.uid(), p_section);
$$;

-- ---------- قائمة الانتظار ----------
create or replace function join_waitlist(p_section int)
returns text language plpgsql security definer set search_path = public as $$
declare v_reason text;
begin
    v_reason := check_eligibility(auth.uid(), p_section);
    if v_reason is distinct from 'section_full' then
        return coalesce(v_reason, 'section_not_full');
    end if;
    insert into waitlist (section_id, student_id) values (p_section, auth.uid())
    on conflict do nothing;
    return 'ok';
end;
$$;

-- لما مكان يفضى: أول طالب مؤهل في القائمة يتسجل تلقائيًا
create or replace function promote_waitlist(p_section int)
returns void language plpgsql security definer set search_path = public as $$
declare
    w      waitlist%rowtype;
    v_code text;
begin
    for w in select * from waitlist where section_id = p_section order by created_at loop
        exit when (select enrolled_count >= capacity from sections where id = p_section);
        v_code := _add_course(w.student_id, p_section);
        if v_code = 'ok' then
            delete from waitlist where id = w.id;
            perform notify(w.student_id, 'مكان فضي في سكشن',
                           'اتضافت المادة لطلبك من قائمة الانتظار. ابعت الطلب للمرشد.');
        end if;
    end loop;
end;
$$;

create or replace function _release_seat(p_enrollment int, p_new_status enrollment_status)
returns void language plpgsql security definer set search_path = public as $$
declare v_section int;
begin
    update enrollments set status = p_new_status, changed_at = now()
    where id = p_enrollment returning section_id into v_section;
    update sections set enrolled_count = enrolled_count - 1 where id = v_section;
    perform promote_waitlist(v_section);
end;
$$;

-- ---------- حذف / انسحاب (مواد 13 و 14) ----------
create or replace function remove_course(p_enrollment int)
returns text language plpgsql security definer set search_path = public as $$
declare
    e      enrollments%rowtype;
    v_sem  semesters%rowtype;
    v_min  int;
    v_cred int;
begin
    select * into e from enrollments where id = p_enrollment and student_id = auth.uid();
    if not found then return 'not_found'; end if;
    select sm.* into v_sem from semesters sm join sections s on s.semester_id = sm.id where s.id = e.section_id;

    -- لسه في السلة ومتعتمدش: يتشال عادي
    if e.status = 'requested' then
        perform _release_seat(e.id, 'dropped');
        update registration_requests set status = 'draft'
        where id = e.request_id and status <> 'draft';
        return 'ok';
    end if;
    if e.status <> 'enrolled' then return 'not_active'; end if;

    -- الحذف لازم ميخليش الطالب تحت الحد الأدنى (مادة 13)
    select p.min_credits_per_term into v_min
    from students st join programs p on p.id = st.program_id where st.id = e.student_id;
    select c.credits into v_cred from sections s join courses c on c.id = s.course_id where s.id = e.section_id;

    if current_date <= v_sem.drop_deadline then
        if v_min is not null and v_sem.term <> 'summer'
           and registered_credits(e.student_id, v_sem.id) - v_cred < v_min then
            return 'below_min_credits';
        end if;
        perform _release_seat(e.id, 'dropped');
        delete from course_attempts where enrollment_id = e.id;
        return 'dropped';
    elsif current_date <= v_sem.withdraw_deadline then
        perform _release_seat(e.id, 'withdrawn');
        update course_attempts set grade = 'W' where enrollment_id = e.id;
        return 'withdrawn';
    end if;
    return 'withdraw_deadline_passed';
end;
$$;

-- ---------- دورة الموافقة (مادة 7 و 23) ----------
create or replace function submit_request()
returns text language plpgsql security definer set search_path = public as $$
declare r registration_requests%rowtype; v_advisor uuid;
begin
    select rr.* into r from registration_requests rr join semesters s on s.id = rr.semester_id
    where rr.student_id = auth.uid() and s.is_current;
    if not found or r.status <> 'draft' then return 'no_draft_request'; end if;
    if not exists (select 1 from enrollments where request_id = r.id and status = 'requested') then
        return 'empty_request';
    end if;

    update registration_requests set status = 'pending_advisor', submitted_at = now() where id = r.id;
    select advisor_id into v_advisor from students where id = r.student_id;
    if v_advisor is not null then
        perform notify(v_advisor, 'طلب تسجيل جديد', 'فيه طالب بعت طلب تسجيل محتاج مراجعتك.');
    end if;
    return 'ok';
end;
$$;

-- المرشد يسمح بمادة إضافية فوق الحد لو هتؤدي للتخرج (مادة 9-ت)
create or replace function allow_graduation_extra(p_request int)
returns text language plpgsql security definer set search_path = public as $$
begin
    update registration_requests r set graduation_extra_allowed = true
    from students st
    where r.id = p_request and st.id = r.student_id and st.advisor_id = auth.uid();
    if not found then return 'not_allowed'; end if;
    return 'ok';
end;
$$;

create or replace function _reject_request(p_request int)
returns void language plpgsql security definer set search_path = public as $$
declare v_id int;
begin
    update registration_requests set status = 'rejected' where id = p_request;
    for v_id in select id from enrollments where request_id = p_request and status = 'requested' loop
        perform _release_seat(v_id, 'rejected');
    end loop;
end;
$$;

create or replace function advisor_decide(p_request int, p_approve boolean, p_note text default null)
returns text language plpgsql security definer set search_path = public as $$
declare r registration_requests%rowtype; c record;
begin
    select rr.* into r from registration_requests rr join students st on st.id = rr.student_id
    where rr.id = p_request and st.advisor_id = auth.uid();
    if not found then return 'not_allowed'; end if;
    if r.status <> 'pending_advisor' then return 'wrong_status'; end if;

    update registration_requests
    set advisor_id = auth.uid(), advisor_decided_at = now(), advisor_note = p_note,
        status = case when p_approve then 'pending_coordinator'::request_status else status end
    where id = p_request;

    if p_approve then
        perform notify(r.student_id, 'موافقة المرشد', 'المرشد وافق على طلبك، في انتظار اعتماد منسق البرنامج.');
        for c in select id from profiles where role = 'coordinator' loop
            perform notify(c.id, 'طلب محتاج اعتماد', 'فيه طلب تسجيل وافق عليه المرشد.');
        end loop;
    else
        perform _reject_request(p_request);
        perform notify(r.student_id, 'تم رفض الطلب', coalesce(p_note, 'المرشد رفض طلب التسجيل.'));
    end if;
    return 'ok';
end;
$$;

create or replace function coordinator_decide(p_request int, p_approve boolean, p_note text default null)
returns text language plpgsql security definer set search_path = public as $$
declare r registration_requests%rowtype;
begin
    if current_user_role() not in ('coordinator', 'admin') then return 'not_allowed'; end if;
    select * into r from registration_requests where id = p_request;
    if not found or r.status <> 'pending_coordinator' then return 'wrong_status'; end if;

    update registration_requests
    set coordinator_id = auth.uid(), coordinator_decided_at = now(), coordinator_note = p_note,
        status = case when p_approve then 'approved'::request_status else status end
    where id = p_request;

    if p_approve then
        -- المواد تبقى مسجلة نهائيًا، وتتفتح لها محاولة في السجل الأكاديمي
        insert into course_attempts (student_id, course_id, semester_id, enrollment_id, is_improvement)
        select e.student_id, s.course_id, s.semester_id, e.id, e.is_improvement
        from enrollments e join sections s on s.id = e.section_id
        where e.request_id = p_request and e.status = 'requested';

        update enrollments set status = 'enrolled', changed_at = now()
        where request_id = p_request and status = 'requested';

        perform notify(r.student_id, 'تم اعتماد التسجيل', 'تسجيلك اتعمد نهائيًا.');
    else
        perform _reject_request(p_request);
        perform notify(r.student_id, 'تم رفض الطلب', coalesce(p_note, 'منسق البرنامج رفض طلب التسجيل.'));
    end if;
    return 'ok';
end;
$$;

-- ---------- بعد رصد الدرجات: الإنذارات الأكاديمية (مادة 20) ----------
create or replace function record_semester_warnings(p_semester int)
returns int language plpgsql security definer set search_path = public as $$
declare v_count int;
begin
    if current_user_role() <> 'admin' then raise exception 'not_allowed'; end if;
    if (select term from semesters where id = p_semester) = 'summer' then return 0; end if;

    insert into academic_warnings (student_id, semester_id, semester_gpa)
    select x.student_id, p_semester, x.gpa
    from (select distinct student_id, semester_gpa(student_id, p_semester) as gpa
          from course_attempts where semester_id = p_semester) x
    where x.gpa < 2.0
    on conflict do nothing;
    get diagnostics v_count = row_count;
    return v_count;
end;
$$;

-- ---------- واجهات آمنة للعرض في التطبيق ----------
-- الـ functions اللي بتاخد p_student متقفلة عن التطبيق (تحت)، عشان محدش يشوف معدل طالب تاني.
-- التطبيق يستخدم دول بدالها:

-- ملخص الطالب الحالي (للطالب نفسه)
create or replace function my_academic_summary()
returns table (gpa numeric, earned_credits int, level text, max_credits int, registered_credits int)
language sql stable security definer set search_path = public as $$
    select student_gpa(auth.uid()), earned_credits(auth.uid()), student_level(auth.uid()),
           max_credits(auth.uid(), s.id), registered_credits(auth.uid(), s.id)
    from semesters s where s.is_current
    union all
    select student_gpa(auth.uid()), earned_credits(auth.uid()), student_level(auth.uid()), null, null
    where not exists (select 1 from semesters where is_current)
$$;

-- ملخص طالب معين (للمرشد بتاعه أو المنسق أو الأدمن)
create or replace function student_academic_summary(p_student uuid)
returns table (gpa numeric, earned_credits int, level text, max_credits int, registered_credits int)
language plpgsql stable security definer set search_path = public as $$
begin
    if not (exists (select 1 from students where id = p_student and advisor_id = auth.uid())
            or current_user_role() in ('coordinator', 'admin')) then
        raise exception 'not_allowed';
    end if;
    return query
        select student_gpa(p_student), earned_credits(p_student), student_level(p_student),
               max_credits(p_student, s.id), registered_credits(p_student, s.id)
        from semesters s where s.is_current;
end;
$$;

-- هل الطالب الحالي يقدر يسجل السكشن ده؟ (عشان التطبيق يعرض السبب قبل ما يضغط)
create or replace function my_eligibility(p_section int)
returns text language sql stable security definer set search_path = public as $$
    select check_eligibility(auth.uid(), p_section);
$$;

-- الـ functions الداخلية مش مسموح للتطبيق يناديها مباشرة
revoke execute on function _add_course(uuid, int), _release_seat(int, enrollment_status),
                           _reject_request(int), promote_waitlist(int), notify(uuid, text, text),
                           student_gpa(uuid), semester_gpa(uuid, int), earned_credits(uuid),
                           student_level(uuid), has_passed(uuid, int, text), max_credits(uuid, int),
                           registered_credits(uuid, int), check_eligibility(uuid, int)
    from public, anon, authenticated;
revoke all on effective_attempts from anon, authenticated;
