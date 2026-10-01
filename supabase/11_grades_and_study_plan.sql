-- =====================================================================
-- 11_grades_and_study_plan.sql
-- 1) الأدمن يدخل درجات الطالب (السجل الأكاديمي)
-- 2) الطالب يشوف خطته: خلص إيه وفاضل إيه
-- الدرجات بتتسجل في course_attempts، والمعدل والساعات والمتطلبات
-- بيتحسبوا منها تلقائيًا بالـ functions الموجودة في 02
-- =====================================================================

-- ---------- فصول سابقة عشان درجات السنين اللي فاتت تتسجل عليها ----------
insert into semesters (academic_year, term, starts_on, ends_on, registration_opens,
                       late_registration_end, add_deadline, drop_deadline, withdraw_deadline)
select y || '/' || (y + 1), t.term::term_type, t.st, t.st + t.weeks * 7, t.st - t.opens,
       t.st, t.st + t.add_d, t.st + t.drop_d, t.st + t.wd_d
from generate_series(2022, 2025) y
cross join lateral (values
    ('fall',   make_date(y, 10, 1),     18, 21, 6, 13, 69),
    ('spring', make_date(y + 1, 2, 15), 18, 7,  6, 13, 69),
    ('summer', make_date(y + 1, 7, 1),  8,  7,  2, 6,  34)
) as t(term, st, weeks, opens, add_d, drop_d, wd_d)
on conflict (academic_year, term) do nothing;

-- ---------- خطة الطالب: كل مواد برنامجه ومع كل مادة حالته فيها ----------
create type student_plan_row as (
    course_id      int,
    code           text,
    title          text,
    credits        int,
    kind           course_kind,
    phase          program_phase,
    requirement    requirement_type,
    elective_group text,
    plan_year      int,          -- 0 = إعدادي ... 4، أو null
    plan_term      int,          -- 1 / 2، أو null
    grade          text,         -- التقدير المحسوب (الأعلى لو نجح، آخر محاولة لو لسه)
    status         text,         -- passed / registered / failed / remaining
    prereqs_met    boolean,      -- كل المتطلبات السابقة متحققة
    offered        boolean,      -- ليها سكشن في الترم الحالي
    prerequisites  jsonb,        -- [{code, title, min_grade, passed}]
    attempts       jsonb         -- [{semester_id, academic_year, term, grade}]
);

create or replace function _student_plan(p_student uuid)
returns setof student_plan_row
language sql stable security definer set search_path = public as $$
    select c.id, c.code, c.title, c.credits, c.kind, pc.phase, pc.requirement, eg.name,
           pc.plan_year::int, pc.plan_term::int,
           ea.grade,
           case
               when ea.is_passing then 'passed'
               when exists (select 1 from enrollments e
                            join sections s on s.id = e.section_id
                            join semesters sm on sm.id = s.semester_id and sm.is_current
                            where e.student_id = p_student and s.course_id = c.id
                              and e.status in ('requested', 'enrolled')) then 'registered'
               when ea.grade is not null then 'failed'
               else 'remaining'
           end,
           not exists (select 1 from course_prerequisites cp
                       where cp.course_id = c.id
                         and not has_passed(p_student, cp.prerequisite_id, cp.min_grade)),
           exists (select 1 from sections s join semesters sm on sm.id = s.semester_id and sm.is_current
                   where s.course_id = c.id),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'code', p.code, 'title', p.title, 'min_grade', cp.min_grade,
                        'passed', has_passed(p_student, p.id, cp.min_grade)) order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'semester_id', sm.id, 'academic_year', sm.academic_year,
                        'term', sm.term, 'grade', a.grade) order by sm.starts_on)
                     from course_attempts a join semesters sm on sm.id = a.semester_id
                     where a.student_id = p_student and a.course_id = c.id), '[]'::jsonb)
    from students st
    join program_courses pc on pc.program_id = st.program_id
    join courses c          on c.id = pc.course_id
    left join elective_groups eg  on eg.id = pc.elective_group_id
    left join effective_attempts ea on ea.student_id = st.id and ea.course_id = c.id
    where st.id = p_student
    order by pc.plan_year nulls last, pc.plan_term, pc.phase, c.code;
$$;

-- للطالب نفسه
create or replace function my_study_plan()
returns setof student_plan_row
language sql stable security definer set search_path = public as $$
    select * from _student_plan(auth.uid());
$$;

-- لطالب معين (الأدمن / المنسق / المرشد بتاعه)
create or replace function admin_student_plan(p_student uuid)
returns setof student_plan_row
language plpgsql stable security definer set search_path = public as $$
begin
    if not (current_user_role() in ('admin', 'coordinator')
            or exists (select 1 from students where id = p_student and advisor_id = auth.uid())) then
        raise exception 'not_allowed';
    end if;
    return query select * from _student_plan(p_student);
end;
$$;

-- كل الطلاب ومع كل واحد ملخصه الأكاديمي
create or replace function admin_list_students()
returns table (
    id uuid, university_code text, full_name text, program text, status text,
    gpa numeric, earned_credits int, total_credits int, level text
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() not in ('admin', 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select st.id, pr.university_code, pr.full_name, p.name_ar, st.status,
           student_gpa(st.id), earned_credits(st.id), p.total_credits, student_level(st.id)
    from students st
    join profiles pr on pr.id = st.id
    join programs p  on p.id = st.program_id
    order by pr.university_code;
end;
$$;

-- ---------- إدخال الدرجات ----------
-- الأكواد: ok / not_allowed / student_not_found / not_in_study_plan / semester_not_found / invalid_grade
-- لو فيه درجة للمادة في نفس الفصل بتتعدل، غير كده بتتضاف محاولة جديدة
create or replace function admin_set_grade(p_student uuid, p_course int, p_semester int, p_grade text)
returns text language plpgsql security definer set search_path = public as $$
declare v_code text;
begin
    if current_user_role() is distinct from 'admin' then return 'not_allowed'; end if;
    if not exists (select 1 from students where id = p_student) then return 'student_not_found'; end if;
    if not exists (select 1 from program_courses pc join students st on st.program_id = pc.program_id
                   where st.id = p_student and pc.course_id = p_course) then
        return 'not_in_study_plan';
    end if;
    if not exists (select 1 from semesters where id = p_semester) then return 'semester_not_found'; end if;
    if not exists (select 1 from grade_scale where letter = p_grade) then return 'invalid_grade'; end if;

    insert into course_attempts (student_id, course_id, semester_id, grade, is_improvement)
    values (p_student, p_course, p_semester, p_grade,
            exists (select 1 from course_attempts a
                    join grade_scale g on g.letter = a.grade
                    where a.student_id = p_student and a.course_id = p_course
                      and a.semester_id <> p_semester and g.is_passing))
    on conflict (student_id, course_id, semester_id) do update set grade = excluded.grade;

    select code into v_code from courses where id = p_course;
    perform notify(p_student, 'تم رصد درجة', 'تم رصد تقدير ' || p_grade || ' في مادة ' || v_code || '.');
    return 'ok';
end;
$$;

-- الأكواد: ok / not_allowed / not_found
-- المحاولة المرتبطة بتسجيل معتمد مبتتحذفش، درجتها بس بتتمسح
create or replace function admin_delete_grade(p_student uuid, p_course int, p_semester int)
returns text language plpgsql security definer set search_path = public as $$
declare a course_attempts%rowtype;
begin
    if current_user_role() is distinct from 'admin' then return 'not_allowed'; end if;
    select * into a from course_attempts
    where student_id = p_student and course_id = p_course and semester_id = p_semester;
    if not found then return 'not_found'; end if;

    if a.enrollment_id is not null then
        update course_attempts set grade = null where id = a.id;
    else
        delete from course_attempts where id = a.id;
    end if;
    return 'ok';
end;
$$;

revoke execute on function _student_plan(uuid) from public, anon, authenticated;
grant execute on function my_study_plan(), admin_student_plan(uuid), admin_list_students(),
                          admin_set_grade(uuid, int, int, text), admin_delete_grade(uuid, int, int)
    to authenticated;
revoke execute on function my_study_plan(), admin_student_plan(uuid), admin_list_students(),
                           admin_set_grade(uuid, int, int, text), admin_delete_grade(uuid, int, int)
    from public, anon;
