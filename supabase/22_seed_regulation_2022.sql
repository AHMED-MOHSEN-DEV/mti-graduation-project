-- =====================================================================
-- 22_seed_regulation_2022.sql — لائحة 2022 (هندسة الاتصالات، 160 ساعة)
--
-- مصدرها: "communication program regulation 2022.pdf" (المواد، الساعات، السنة والترم من الـ chart،
-- والمتطلبات من أسهم الـ Prerequisite Chart). بتتعمل من خلال sm_create_regulation_package
-- بنفس مسار معالج اللائحة في التطبيق، وبتبقى مسودة (غير منشورة) لحد ما مسئول النظام ينشرها.
-- الملف نفسه موجود كـ templates/regulation_2022_plan.csv.
-- ملاحظات: مواد الاختياري (UR / Major / FR) معرفة كمجموعات بحدها الأدنى ومفيهاش مواد لسه،
-- لأن اللايحة مفيهاش قايمة بالمواد الاختيارية. مسئول النظام يضيفها من شاشة اللوائح.
-- بيشتغل بحساب أول مسئول نظام موجود؛ لو مفيش بيتخطى بتنبيه.
-- =====================================================================
do $seed$
declare
    v_mgr  uuid;
    v_rows jsonb;
    v_res  jsonb;
    v_reg  int;
begin
    if exists (select 1 from regulations where code = 'R2022') then return; end if;
    select id into v_mgr from profiles where role = 'system_manager' order by created_at limit 1;
    if v_mgr is null then
        raise notice 'no system_manager account: R2022 seed skipped';
        return;
    end if;
    perform set_config('request.jwt.claims', jsonb_build_object('sub', v_mgr, 'role', 'authenticated')::text, true);

    select jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
        'type', t.type, 'code', t.code, 'title', t.title, 'credits', t.credits, 'kind', t.kind,
        'year', t.year, 'term', t.term, 'group', t.grp, 'prerequisites', t.pre,
        'min_earned_credits', t.minc)) order by t.ord)
    into v_rows
    from (values
        (1, 'group', 'UR_ELEC', 'University Requirements Electives', 6, null, 3, null, null, null, null)
        ,(2, 'group', 'MAJ_ELEC', 'Major Electives', 15, null, 3, null, null, null, null)
        ,(3, 'group', 'FR_ELEC', 'Faculty Requirements Elective', 3, null, 3, null, null, null, null)
        ,(4, 'course', 'EMP 011', 'Mathematics-I', 3, 'regular', 0, 1, null, null, null)
        ,(5, 'course', 'EMP 021', 'Mechanics-I', 3, 'regular', 0, 1, null, null, null)
        ,(6, 'course', 'EMP 031', 'Physics-I', 3, 'regular', 0, 1, null, null, null)
        ,(7, 'course', 'EMP 041', 'Chemistry', 3, 'regular', 0, 1, null, null, null)
        ,(8, 'course', 'EMP 051', 'Engineering Graphics', 3, 'regular', 0, 1, null, null, null)
        ,(9, 'course', 'HUM 011', 'Technical English', 1, 'regular', 0, 1, null, null, null)
        ,(10, 'course', 'EMP 012', 'Mathematics-II', 3, 'regular', 0, 2, null, 'EMP 011', null)
        ,(11, 'course', 'EMP 022', 'Mechanics-II', 3, 'regular', 0, 2, null, 'EMP 021', null)
        ,(12, 'course', 'EMP 032', 'Physics-II', 3, 'regular', 0, 2, null, 'EMP 031', null)
        ,(13, 'course', 'ELE 061', 'Introduction to Computers', 2, 'regular', 0, 2, null, null, null)
        ,(14, 'course', 'MEC 061', 'Principles of Manufacturing Engineering', 3, 'regular', 0, 2, null, null, null)
        ,(15, 'course', 'HUM 021', 'History of Engineering and Technology', 2, 'regular', 0, 2, null, null, null)
        ,(16, 'course', 'EMP 113', 'Probability and Statistics', 3, 'regular', 1, 1, null, 'EMP 012', null)
        ,(17, 'course', 'ELE 121', 'Logic Design-I', 3, 'regular', 1, 1, null, null, null)
        ,(18, 'course', 'ELE 111', 'Electrical Circuits-I', 3, 'regular', 1, 1, null, 'EMP 032', null)
        ,(19, 'course', 'ELE 161', 'Computer Programming', 3, 'regular', 1, 1, null, 'ELE 061', null)
        ,(20, 'course', 'EMP 131', 'Modern Physics', 2, 'regular', 1, 1, null, 'EMP 032', null)
        ,(21, 'course', 'HUM 141', 'Presentation Skills', 2, 'regular', 1, 1, null, null, null)
        ,(22, 'course', 'EMP 114', 'Differential Equations', 3, 'regular', 1, 2, null, 'EMP 012', null)
        ,(23, 'course', 'ELE 141', 'Electrical Measurements and Instrumentation', 2, 'regular', 1, 2, null, 'ELE 111', null)
        ,(24, 'course', 'ELE 112', 'Electrical Circuits-II', 3, 'regular', 1, 2, null, 'ELE 111', null)
        ,(25, 'course', 'ELE 151', 'Data Structures', 3, 'regular', 1, 2, null, 'ELE 161', null)
        ,(26, 'course', 'ELE 113', 'Electronic Circuits-I', 3, 'regular', 1, 2, null, 'EMP 131', null)
        ,(27, 'course', 'TRN X11', 'Technical Report Writing', 2, 'regular', 1, 2, null, 'HUM 011', null)
        ,(28, 'course', 'EMP 216', 'Multivariable Calculus and Special Functions', 3, 'regular', 2, 1, null, 'EMP 114', null)
        ,(29, 'course', 'ELE 222', 'Logic Design-II', 3, 'regular', 2, 1, null, 'ELE 121', null)
        ,(30, 'course', 'ELE 221', 'Microprocessor', 3, 'regular', 2, 1, null, 'ELE 121', null)
        ,(31, 'course', 'ELE 223', 'Computer Organization', 2, 'regular', 2, 1, null, 'ELE 161', null)
        ,(32, 'course', 'ELE 211', 'Electronic Circuits-II', 3, 'regular', 2, 1, null, 'ELE 113', null)
        ,(33, 'course', 'HUM X41', 'Critical Thinking', 2, 'regular', 2, 1, null, null, null)
        ,(34, 'course', 'EMP 217', 'Numerical Analysis', 2, 'regular', 2, 2, null, 'EMP 113', null)
        ,(35, 'course', 'ELE 242', 'Electromagnetic Fields', 2, 'regular', 2, 2, null, 'EMP 216;EMP 032', null)
        ,(36, 'course', 'ELE 224', 'Embedded Systems', 3, 'regular', 2, 2, null, 'ELE 221', null)
        ,(37, 'course', 'ELE 231', 'Electrical Machines-I', 3, 'regular', 2, 2, null, 'ELE 112', null)
        ,(38, 'course', 'ELE 271', 'Automatic Control Systems', 3, 'regular', 2, 2, null, 'EMP 114', null)
        ,(39, 'course', 'ELE 241', 'Signal Analysis', 3, 'regular', 2, 2, null, 'EMP 114', null)
        ,(40, 'course', 'ELE 312', 'Analog Integrated Circuit Design', 2, 'regular', 3, 1, null, 'ELE 211', null)
        ,(41, 'course', 'ELE 311', 'Integrated Circuits and Systems', 3, 'regular', 3, 1, null, 'ELE 211', null)
        ,(42, 'course', 'ELE 371', 'Digital Control Systems', 3, 'regular', 3, 1, null, 'ELE 271', null)
        ,(43, 'course', 'ELE 342', 'Analog Communication Systems', 3, 'regular', 3, 1, null, 'ELE 241', null)
        ,(44, 'course', 'ELE 341', 'Digital Signal Processing', 3, 'regular', 3, 1, null, 'ELE 241', null)
        ,(45, 'course', 'ELE 343', 'Electromagnetic Waves', 3, 'regular', 3, 2, null, 'ELE 242', null)
        ,(46, 'course', 'ELE 345', 'Optical Fiber Communications', 3, 'regular', 3, 2, null, 'ELE 342', null)
        ,(47, 'course', 'ELE 344', 'Digital Communication Systems', 3, 'regular', 3, 2, null, 'ELE 342', null)
        ,(48, 'course', 'ELE 348', 'Statistical Signal Processing', 2, 'regular', 3, 2, null, 'ELE 341', null)
        ,(49, 'course', 'ELE 441', 'Microwave Engineering', 3, 'regular', 4, 1, null, 'ELE 343', null)
        ,(50, 'course', 'ELE 403', 'Graduation Project-I', 1, 'project', 4, 1, null, null, 115)
        ,(51, 'course', 'ELE 442', 'Communication Systems', 3, 'regular', 4, 1, null, 'ELE 344', null)
        ,(52, 'course', 'ELE 444', 'Antenna and Wave Propagation', 3, 'regular', 4, 2, null, 'ELE 441', null)
        ,(53, 'course', 'ELE 443', 'Communication Networks', 2, 'regular', 4, 2, null, 'ELE 342', null)
        ,(54, 'course', 'ELE 404', 'Graduation Project-II', 3, 'project', 4, 2, null, 'ELE 403', null)
    ) as t(ord, type, code, title, credits, kind, year, term, grp, pre, minc);

    v_res := sm_create_regulation_package(
        jsonb_build_object('code', 'R2022', 'name_ar', 'لائحة الساعات المعتمدة 2022',
            'name_en', 'Credit hours regulation 2022', 'effective_year', 2022,
            'max_credits_default', 18, 'max_credits_high', 21, 'high_gpa_threshold', 3.0,
            'max_credits_summer', 9, 'max_credits_low', 14, 'low_gpa_threshold', 2.0,
            'max_credits_summer_low', 8),
        jsonb_build_object('code', 'COMM22', 'name_ar', 'هندسة الاتصالات - لائحة 2022',
            'name_en', 'Communication Engineering (2022)', 'total_credits', 160),
        v_rows, false);
    if (v_res->>'applied')::boolean is not true then
        raise exception 'R2022 seed failed: %', v_res::text;
    end if;
end
$seed$;
