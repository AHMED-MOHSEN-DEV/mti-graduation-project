-- =====================================================================
-- 10_plan_terms.sql — مكان كل مادة في الخطة: السنة والترم
-- المصدر: استمارة الإرشاد الأكاديمي للبرنامج (Preparatory + Phase A/B/C/D،
-- وكل واحدة ترم أول وترم تاني)
-- plan_year: 0 = إعدادي، 1 = Phase A، 2 = Phase B، 3 = Phase C، 4 = Phase D
-- المواد اللي مش في الاستمارة (التدريب الصيفي وبعض الاختياري) بتفضل null
-- =====================================================================

alter table program_courses
    add column plan_year smallint check (plan_year between 0 and 4),
    add column plan_term smallint check (plan_term in (1, 2)),
    add constraint program_courses_plan_slot check ((plan_year is null) = (plan_term is null));

update program_courses pc
set plan_year = x.y, plan_term = x.t
from (values
    -- إعدادي
    ('MATH 101',0,1), ('BENG 103',0,1), ('BENG 105',0,1), ('PHY 107',0,1), ('CHM 106',0,1),
    ('LNG 116',0,1),  ('HUM 115',0,1),  ('COMP 109',0,1), ('BENG 110',0,1),
    ('MATH 102',0,2), ('BENG 104',0,2), ('PHY 108',0,2),  ('BENG 114',0,2), ('COMP 113',0,2),
    ('BENG 111',0,2),
    -- Phase A
    ('ELTE 201',1,1), ('ELTE 204',1,1), ('ELTE 205',1,1), ('ELTE 209',1,1), ('ELTE 228',1,1),
    ('ELTE 222',1,1), ('ELTE 226',1,1),
    ('ELTE 202',1,2), ('ELTE 206',1,2), ('ELTE 210',1,2), ('ELTE 211',1,2), ('ELTE 224',1,2),
    ('ELTE 227',1,2),
    -- Phase B
    -- ⚠ الاستمارة مكرر فيها ELTE 224 هنا كمان (في الترم الأول)، و ELTE 221 مش موجودة خالص.
    --   غالبًا المقصود ELTE 221، بس سيبناها من غير ترم لحد ما الكلية تأكد.
    ('ELTE 203',2,1), ('ELTE 207',2,1), ('ELTE 213',2,1), ('ELTE 214',2,1), ('ELTE 219',2,1),
    ('ELTE 220',2,1), ('ELTE 223',2,1), ('ELTE 218',2,1),
    -- الاستمارة كاتبة "ELTE 214 Communication Systems (II)" والمقصود ELTE 215
    ('ELTE 208',2,2), ('ELTE 212',2,2), ('ELTE 215',2,2), ('ELTE 216',2,2), ('ELTE 217',2,2),
    ('ELTE 225',2,2),
    -- Phase C
    ('ELTE 302',3,1), ('ELTE 304',3,1), ('ELTE 306',3,1), ('ELTE 312',3,1), ('ELTE 320',3,1),
    ('ELTE 321',3,1), ('ELTE 301',3,1),
    ('ELTE 307',3,2), ('ELTE 303',3,2), ('ELTE 305',3,2), ('ELTE 308',3,2), ('ELTE 311',3,2),
    ('ELTE 324',3,2),
    -- Phase D
    ('ELTE 313',4,1), ('ELTE 309',4,1), ('ELTE 310',4,1), ('ELTE 322',4,1), ('ELTE 328',4,1),
    ('ELTE 327',4,1), ('ELTE 323',4,1),
    ('ELTE 314',4,2), ('ELTE 315',4,2), ('ELTE 316',4,2), ('ELTE 326',4,2), ('ELTE 325',4,2)
) as x(code, y, t)
join courses  c on c.code = x.code
join programs p on p.code = 'COMM'
where pc.course_id = c.id and pc.program_id = p.id;

-- ---------- الـ functions اللي بتعرض المواد بترجع السنة والترم ----------
-- نوع الرجوع اتغير، فلازم drop الأول

drop function my_offered_sections();
create function my_offered_sections()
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
    prerequisites   jsonb,         -- [{code, title, passed}]
    plan_year       int,           -- 0 = إعدادي ... 4، أو null
    plan_term       int            -- 1 / 2، أو null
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
                     where cp.course_id = c.id), '[]'::jsonb),
           pc.plan_year::int, pc.plan_term::int
    from sections s
    join semesters sm        on sm.id = s.semester_id and sm.is_current
    join courses c           on c.id = s.course_id
    join students st         on st.id = auth.uid()
    join program_courses pc  on pc.program_id = st.program_id and pc.course_id = c.id
    left join elective_groups eg on eg.id = pc.elective_group_id
    order by pc.plan_year nulls last, pc.plan_term, pc.phase, c.code, s.section_no;
$$;

drop function admin_prerequisite_map(int);
create function admin_prerequisite_map(p_program int default null)
returns table (
    course_id     int,
    code          text,
    title         text,
    credits       int,
    phase         program_phase,
    requirement   requirement_type,
    prerequisites jsonb,     -- [{course_id, code, title, min_grade}]
    unlocks       jsonb,     -- [{course_id, code, title}]  المواد اللي المادة دي متطلب ليها
    plan_year     int,
    plan_term     int
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() not in ('admin', 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select c.id, c.code, c.title, c.credits, pc.phase, pc.requirement,
           coalesce((select jsonb_agg(jsonb_build_object('course_id', p.id, 'code', p.code,
                                                          'title', p.title, 'min_grade', cp.min_grade)
                                      order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object('course_id', d.id, 'code', d.code, 'title', d.title)
                                      order by d.code)
                     from course_prerequisites cp join courses d on d.id = cp.course_id
                     where cp.prerequisite_id = c.id), '[]'::jsonb),
           pc.plan_year::int, pc.plan_term::int
    from courses c
    left join program_courses pc on pc.course_id = c.id
                                and pc.program_id = coalesce(p_program, pc.program_id)
    where p_program is null or pc.program_id = p_program
    order by pc.plan_year nulls last, pc.plan_term, pc.phase nulls last, c.code;
end;
$$;

grant execute on function my_offered_sections(), admin_prerequisite_map(int) to authenticated;
revoke execute on function my_offered_sections(), admin_prerequisite_map(int) from public, anon;
