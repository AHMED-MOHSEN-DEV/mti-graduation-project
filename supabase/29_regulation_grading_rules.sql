-- =====================================================================
-- 29_regulation_grading_rules.sql — قواعد التقديرات جزء من كل لائحة (من نص لائحتي 2007 و2022)
--
-- 1) جدول التقديرات: A+ (لائحة 2022: 97% فأكثر = 4.00) و IP (مشروع التخرج المستمر، 2022 مادة 11).
-- 2) أعمدة جديدة في اللائحة:
--    grade_letters      التقديرات المسموح بيها في اللائحة (null = كل جدول التقديرات).
--                       2007 مفيهاش A+ ولا IP (جدول 2 و3 في اللائحة).
--    retake_max_grade   أقصى تقدير للمادة المعادة بعد الرسوب (2022 مادة 16: B+). null = من غير حد.
--    max_improvements   أقصى عدد مرات تحسين خلال الدراسة (2022 مادة 16: 5). null = مفتوح.
-- 3) رصد الدرجة (admin_set_grade و instructor_set_grade) بيرفض:
--    grade_not_in_regulation   تقدير مش في لائحة الطالب
--    retake_grade_capped       أعلى من حد الإعادة لمادة الطالب رسب فيها قبل كده ولسه ما نجحش
-- 4) التسجيل (check_eligibility) بيرفض improvement_limit_reached لو الطالب استنفد مرات التحسين.
-- 5) sm_set_regulation_grading و sm_set_course_min_credits للشاشات (أدمن ومسئول نظام).
-- 6) تصحيح: PHY 108 في لائحة 2007 مالهاش متطلب سابق (جدول المقررات)، وكانت مربوطة بـ EMP 031 غلط.
-- =====================================================================

-- 1) التقديرات الجديدة
insert into grade_scale (letter, points, min_percent, max_percent, is_passing, counts_in_gpa, description)
values ('A+', 4.00, 97.00, 100.00, true, true, 'لائحة 2022: 97% فأكثر'),
       ('IP', null, null, null, false, false, 'مشروع تخرج مستمر (In Progress) — لائحة 2022')
on conflict (letter) do nothing;

-- 2) قواعد التقديرات في اللائحة
alter table regulations
    add column grade_letters    text[],
    add column retake_max_grade text references grade_scale(letter),
    add column max_improvements int check (max_improvements is null or max_improvements >= 0);

update regulations
   set grade_letters = array['A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D', 'F', 'P', 'FW', 'I', 'W']
 where code = 'R2007';

update regulations
   set grade_letters = null, retake_max_grade = 'B+', max_improvements = 5
 where code = 'R2022';

-- لو التقدير مش مسموح للطالب ده: كود الرفض، وإلا null
create function _grade_rule_error(p_student uuid, p_course int, p_semester int, p_grade text)
returns text language sql stable security definer set search_path = public as $$
    select case
        when r.grade_letters is not null and not (p_grade = any (r.grade_letters)) then 'grade_not_in_regulation'
        when r.retake_max_grade is not null
             and (select points from grade_scale where letter = p_grade)
                 > (select points from grade_scale where letter = r.retake_max_grade)
             and exists (select 1 from course_attempts a
                         join grade_scale g on g.letter = a.grade
                         join semesters s on s.id = a.semester_id
                         where a.student_id = p_student and a.course_id = p_course
                           and a.semester_id <> p_semester and not g.is_passing and g.counts_in_gpa
                           and s.starts_on < (select starts_on from semesters where id = p_semester))
             and not exists (select 1 from course_attempts a
                             join grade_scale g on g.letter = a.grade
                             join semesters s on s.id = a.semester_id
                             where a.student_id = p_student and a.course_id = p_course
                               and a.semester_id <> p_semester and g.is_passing
                               and s.starts_on < (select starts_on from semesters where id = p_semester))
             then 'retake_grade_capped'
        end
    from students st
    join programs p    on p.id = st.program_id
    join regulations r on r.id = p.regulation_id
    where st.id = p_student;
$$;

revoke execute on function _grade_rule_error(uuid, int, int, text) from public, anon, authenticated;

-- 3) رصد الدرجة بيحترم قواعد اللائحة
do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.admin_set_grade(uuid, integer, integer, text)'::regprocedure);
    v_new := replace(v_def, 'then return ''invalid_grade''; end if;',
        'then return ''invalid_grade''; end if;' || E'\n' ||
        '    if _grade_rule_error(p_student, p_course, p_semester, p_grade) is not null then' || E'\n' ||
        '        return _grade_rule_error(p_student, p_course, p_semester, p_grade);' || E'\n' ||
        '    end if;');
    if v_new = v_def then raise exception 'admin_set_grade: marker not found'; end if;
    execute v_new;

    v_def := pg_get_functiondef('public.instructor_set_grade(integer, uuid, text)'::regprocedure);
    v_new := replace(v_def, 'update course_attempts set grade = p_grade where enrollment_id = v_enrollment;',
        'if p_grade is not null then' || E'\n' ||
        '        select _grade_rule_error(p_student, s.course_id, s.semester_id, p_grade) into v_code' || E'\n' ||
        '        from sections s where s.id = p_section;' || E'\n' ||
        '        if v_code is not null then return v_code; end if;' || E'\n' ||
        '    end if;' || E'\n\n' ||
        '    update course_attempts set grade = p_grade where enrollment_id = v_enrollment;');
    if v_new = v_def then raise exception 'instructor_set_grade: marker not found'; end if;
    execute v_new;
end $$;

-- 4) حد مرات التحسين في التسجيل
do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.check_eligibility(uuid, integer)'::regprocedure);
    v_new := replace(v_def, '    if v_course.min_earned_credits is not null',
        '    if has_passed(p_student, v_course.id) and exists (' || E'\n' ||
        '        select 1 from students st' || E'\n' ||
        '        join programs p    on p.id = st.program_id' || E'\n' ||
        '        join regulations r on r.id = p.regulation_id' || E'\n' ||
        '        where st.id = p_student and r.max_improvements is not null' || E'\n' ||
        '          and (select count(*) from course_attempts a' || E'\n' ||
        '               where a.student_id = p_student and a.is_improvement)' || E'\n' ||
        '            + (select count(*) from enrollments e' || E'\n' ||
        '               where e.student_id = p_student and e.is_improvement' || E'\n' ||
        '                 and e.status in (''requested'', ''enrolled'')' || E'\n' ||
        '                 and not exists (select 1 from course_attempts a where a.enrollment_id = e.id))' || E'\n' ||
        '            >= r.max_improvements) then' || E'\n' ||
        '        return ''improvement_limit_reached'';' || E'\n' ||
        '    end if;' || E'\n\n' ||
        '    if v_course.min_earned_credits is not null');
    if v_new = v_def then raise exception 'check_eligibility: marker not found'; end if;
    execute v_new;
end $$;

-- 5) دوال الشاشات
-- الأكواد: ok / not_allowed / not_found / invalid_grade / invalid_value
-- p_grade_letters = null أو كل التقديرات → كل جدول التقديرات مسموح
create function sm_set_regulation_grading(
    p_id int, p_grade_letters text[], p_retake_max_grade text, p_max_improvements int)
returns text language plpgsql security definer set search_path = public as $$
declare
    v_letters text[] := p_grade_letters;
    v_cap     text   := nullif(trim(coalesce(p_retake_max_grade, '')), '');
begin
    if not is_admin() then return 'not_allowed'; end if;
    if not exists (select 1 from regulations where id = p_id) then return 'not_found'; end if;

    if v_letters is not null then
        if exists (select 1 from unnest(v_letters) l where not exists (select 1 from grade_scale where letter = l))
           or not ('F' = any (v_letters))
           or not exists (select 1 from unnest(v_letters) l join grade_scale g on g.letter = l
                          where g.is_passing and g.points is not null) then
            return 'invalid_grade';
        end if;
        if not exists (select 1 from grade_scale where not (letter = any (v_letters))) then
            v_letters := null;
        end if;
    end if;

    if v_cap is not null and (
           not exists (select 1 from grade_scale where letter = v_cap and is_passing and points is not null)
           or (v_letters is not null and not (v_cap = any (v_letters)))) then
        return 'invalid_grade';
    end if;
    if p_max_improvements is not null and p_max_improvements < 0 then return 'invalid_value'; end if;

    update regulations
       set grade_letters = v_letters, retake_max_grade = v_cap, max_improvements = p_max_improvements
     where id = p_id;
    return 'ok';
end;
$$;

-- الحد الأدنى من الساعات المنجزة لتسجيل المادة (زي مشروع التخرج). null = مفيش شرط.
-- الأكواد: ok / not_allowed / not_found / invalid_value
create function sm_set_course_min_credits(p_course int, p_min int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if not exists (select 1 from courses where id = p_course) then return 'not_found'; end if;
    if p_min is not null and (p_min < 1 or p_min > 400) then return 'invalid_value'; end if;
    update courses set min_earned_credits = p_min where id = p_course;
    return 'ok';
end;
$$;

revoke execute on function sm_set_regulation_grading(int, text[], text, int), sm_set_course_min_credits(int, int)
from public, anon;
grant execute on function sm_set_regulation_grading(int, text[], text, int), sm_set_course_min_credits(int, int)
to authenticated;

-- 6) تصحيح متطلب PHY 108 (لائحة 2007: من غير متطلب)
delete from course_prerequisites
 where course_id = (select id from courses where code = 'PHY 108')
   and prerequisite_id = (select id from courses where code = 'EMP 031');
