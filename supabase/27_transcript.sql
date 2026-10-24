-- =====================================================================
-- 27_transcript.sql — كشف الدرجات الرسمي (Transcript)
--
-- _transcript(student) بترجع كل اللي محتاجه كشف الدرجات في JSON واحد: بيانات الطالب وبرنامجه
-- ولائحته، والفصول بالترتيب ومواد كل فصل بتقديرها ونقاطها، والمعدل الفصلي والتراكمي بعد كل فصل،
-- والإجمالي. كل الحسابات هنا (نفس قواعد student_gpa و semester_gpa)، والتطبيق بيعرض ويطبع بس.
--   my_transcript()                 للطالب نفسه
--   student_transcript(p_student)   للمرشد (طلابه) والمنسق (برامجه) والأدمن ومسئول النظام
-- =====================================================================

-- المعدل التراكمي لحد فصل معين: نفس منطق effective_attempts (التحسين بياخد الأعلى،
-- والإعادة بعد الرسوب بياخد الأحدث) بس على المحاولات اللي قبله أو فيه.
create function _gpa_until(p_student uuid, p_until date)
returns numeric language sql stable security definer set search_path = public as $$
    select round(sum(points * credits) / nullif(sum(credits), 0), 2)
    from (
        select distinct on (a.course_id)
               g.points, c.credits,
               (g.counts_in_gpa and c.counts_in_gpa and c.credits > 0) as in_gpa
        from course_attempts a
        join grade_scale g on g.letter = a.grade
        join courses     c on c.id = a.course_id
        join semesters   s on s.id = a.semester_id
        where a.student_id = p_student and s.starts_on <= p_until
          and (g.is_passing or g.counts_in_gpa)
        order by a.course_id, g.is_passing desc,
                 case when g.is_passing then g.points end desc nulls last,
                 s.starts_on desc
    ) x
    where in_gpa;
$$;

create function _transcript(p_student uuid)
returns jsonb language sql stable security definer set search_path = public as $$
    select jsonb_build_object(
        'student', jsonb_build_object(
            'id', st.id,
            'university_code', pr.university_code,
            'full_name', pr.full_name,
            'status', st.status,
            'program_code', p.code,
            'program_name', loc_name(p.name_ar, p.name_en),
            'regulation_code', r.code,
            'regulation_name', loc_name(r.name_ar, r.name_en),
            'program_credits', p.total_credits,
            'admission', case when adm.id is null then null
                         else jsonb_build_object('academic_year', adm.academic_year, 'term', adm.term) end),
        'summary', jsonb_build_object(
            'gpa', student_gpa(st.id),
            'earned_credits', earned_credits(st.id),
            'level', student_level(st.id)),
        'semesters', coalesce((
            select jsonb_agg(jsonb_build_object(
                'semester_id', s.id,
                'academic_year', s.academic_year,
                'term', s.term,
                'semester_gpa', semester_gpa(st.id, s.id),
                'cumulative_gpa', _gpa_until(st.id, s.starts_on),
                'attempted_credits', (
                    select coalesce(sum(c.credits), 0)
                    from course_attempts a
                    join courses c on c.id = a.course_id
                    where a.student_id = st.id and a.semester_id = s.id),
                'earned_credits', (
                    select coalesce(sum(c.credits), 0)
                    from course_attempts a
                    join courses c on c.id = a.course_id
                    join grade_scale g on g.letter = a.grade
                    where a.student_id = st.id and a.semester_id = s.id
                      and g.is_passing and c.kind <> 'training'),
                'courses', (
                    select jsonb_agg(jsonb_build_object(
                        'code', c.code,
                        'title', c.title,
                        'credits', c.credits,
                        'grade', a.grade,
                        'points', g.points,
                        'is_improvement', a.is_improvement,
                        'counts_in_gpa', coalesce(g.counts_in_gpa, false) and c.counts_in_gpa and c.credits > 0)
                        order by c.code)
                    from course_attempts a
                    join courses c on c.id = a.course_id
                    left join grade_scale g on g.letter = a.grade
                    where a.student_id = st.id and a.semester_id = s.id))
                order by s.starts_on)
            from semesters s
            where exists (select 1 from course_attempts a where a.student_id = st.id and a.semester_id = s.id)),
            '[]'::jsonb))
    from students st
    join profiles pr   on pr.id = st.id
    join programs p    on p.id = st.program_id
    join regulations r on r.id = p.regulation_id
    left join semesters adm on adm.id = st.admission_semester
    where st.id = p_student;
$$;

create function my_transcript()
returns jsonb language sql stable security definer set search_path = public as $$
    select _transcript(auth.uid());
$$;

create function student_transcript(p_student uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
    if not exists (select 1 from students where id = p_student) then
        raise exception 'student_not_found';
    end if;
    if not (is_admin()
            or exists (select 1 from students where id = p_student and advisor_id = auth.uid())
            or (current_user_role() = 'coordinator'
                and staff_sees_program((select program_id from students where id = p_student)))) then
        raise exception 'not_allowed';
    end if;
    return _transcript(p_student);
end;
$$;

revoke execute on function _gpa_until(uuid, date), _transcript(uuid) from public, anon, authenticated;
revoke execute on function my_transcript(), student_transcript(uuid) from public, anon;
grant execute on function my_transcript(), student_transcript(uuid) to authenticated;
