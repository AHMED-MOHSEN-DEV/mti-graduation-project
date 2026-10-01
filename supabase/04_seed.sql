-- =====================================================================
-- 04_seed.sql — بيانات أساسية من لائحة 2007
-- برنامج هندسة الاتصالات (171 ساعة) + التقديرات + فصل تجريبي
-- =====================================================================

-- ---------- جدول التقديرات (مادة 19 جدول 2 و 3) ----------
-- min_percent شامل، max_percent غير شامل (ما عدا A لحد 100)
insert into grade_scale (letter, points, min_percent, max_percent, is_passing, counts_in_gpa, description) values
    ('A',  4.00, 91, 100, true,  true,  null),
    ('A-', 3.70, 83,  91, true,  true,  null),
    ('B+', 3.30, 77,  83, true,  true,  null),
    ('B',  3.00, 73,  77, true,  true,  null),
    ('B-', 2.70, 70,  73, true,  true,  null),
    ('C+', 2.30, 67,  70, true,  true,  null),
    ('C',  2.00, 63,  67, true,  true,  null),
    ('C-', 1.70, 60,  63, true,  true,  null),
    ('D+', 1.30, 57,  60, true,  true,  null),
    ('D',  1.00, 50,  57, true,  true,  'أقل تقدير للنجاح'),
    ('F',  0.00,  0,  50, false, true,  'راسب — أو أقل من 30% في النهائي'),
    ('P',  null, 60, 100, true,  false, 'ناجح في مقرر صفر ساعات أو تدريب'),
    ('FW', 0.00, null, null, false, true,  'انسحاب إجباري بسبب الغياب أكثر من 25%'),
    ('I',  null, null, null, false, false, 'غير مكتمل — غياب بعذر عن النهائي'),
    ('W',  null, null, null, false, false, 'انسحاب خلال المدة المسموحة (كود داخلي للسيستم)');

-- ---------- البرنامج ----------
insert into programs (code, name_ar, name_en, total_credits)
values ('COMM', 'هندسة الاتصالات', 'Communications Engineering', 171);

-- ---------- المقررات ----------
insert into courses (code, title, credits, lecture_hours, exercise_hours, lab_hours, kind, counts_in_gpa) values
    -- المرحلة التمهيدية
    ('MATH 101', 'Mathematics (I)',                         3, 2, 2, 0, 'regular', true),
    ('MATH 102', 'Mathematics (II)',                        3, 2, 2, 0, 'regular', true),
    ('BENG 103', 'Mechanics (I)',                           3, 2, 2, 0, 'regular', true),
    ('BENG 104', 'Mechanics (II)',                          3, 2, 2, 0, 'regular', true),
    ('BENG 105', 'Production Engineering (I)',              3, 2, 0, 4, 'regular', true),
    ('CHM 106',  'Chemistry (I)',                           3, 2, 2, 1, 'regular', true),
    ('PHY 107',  'Physics (I)',                             3, 2, 2, 1, 'regular', true),
    ('PHY 108',  'Physics (II)',                            3, 2, 2, 1, 'regular', true),
    ('COMP 109', 'Introduction to Computer Programming',   2, 1, 1, 2, 'regular', true),
    ('BENG 110', 'Engineering Drawing (I)',                 2, 1, 0, 3, 'regular', true),
    ('BENG 111', 'Engineering Drawing (II)',                2, 1, 0, 3, 'regular', true),
    ('CHM 112',  'Chemistry (II)',                          2, 1, 1, 2, 'regular', true),
    ('COMP 113', 'Computer Programming',                    2, 1, 1, 2, 'regular', true),
    ('BENG 114', 'Production Engineering (II)',             2, 1, 2, 2, 'regular', true),
    ('HUM 115',  'History of Engineering',                  2, 2, 0, 0, 'regular', true),
    ('LNG 116',  'Technical English (I)',                   2, 2, 0, 0, 'regular', true),
    ('LNG 117',  'Technical English (II)',                  2, 2, 0, 0, 'regular', true),
    ('STR 1',    'Summer Training (I): Computer & Workshop Skills', 5, 0, 0, 60, 'training', false),
    -- المرحلة الأساسية
    ('ELTE 201', 'Mathematics (III)',                       3, 2, 2, 0, 'regular', true),
    ('ELTE 202', 'Mathematics (IV)',                        3, 2, 2, 0, 'regular', true),
    ('ELTE 203', 'Mathematics (V)',                         3, 2, 2, 0, 'regular', true),
    ('ELTE 204', 'Engineering Mechanics',                   3, 2, 2, 1, 'regular', true),
    ('ELTE 205', 'Digital Systems',                         3, 2, 1, 2, 'regular', true),
    ('ELTE 206', 'Logic Circuits',                          3, 2, 1, 2, 'regular', true),
    ('ELTE 207', 'Electromagnetic Fields',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 208', 'Digital Signal Processing',               3, 2, 1, 2, 'regular', true),
    ('ELTE 209', 'Electrical Circuits',                     3, 2, 2, 2, 'regular', true),
    ('ELTE 210', 'Solid State Electronic Circuits',         4, 2, 3, 2, 'regular', true),
    ('ELTE 211', 'Electric Engineering Testing',            3, 2, 1, 2, 'regular', true),
    ('ELTE 212', 'Computer Application',                    3, 2, 1, 2, 'regular', true),
    ('ELTE 213', 'Electronic Engineering',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 214', 'Communication Systems (I)',               3, 2, 1, 2, 'regular', true),
    ('ELTE 215', 'Communication Systems (II)',              3, 2, 1, 2, 'regular', true),
    ('ELTE 216', 'Electromagnetic Principles',              3, 2, 1, 2, 'regular', true),
    ('ELTE 217', 'Electronic Circuits',                     3, 2, 1, 2, 'regular', true),
    ('ELTE 218', 'Electronic Engineering Testing',          2, 1, 1, 2, 'regular', true),
    ('ELTE 219', 'Computer Organization',                   3, 2, 1, 2, 'regular', true),
    ('ELTE 220', 'Civil Engineering',                       3, 2, 1, 2, 'regular', true),
    ('ELTE 221', 'Analogue & Digital Circuit Design',       3, 2, 1, 2, 'regular', true),
    ('ELTE 222', 'Theory of Machines & Design',             4, 3, 2, 0, 'regular', true),
    ('ELTE 223', 'Manufacture Technology',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 224', 'System Dynamics & Control Component',     3, 2, 1, 2, 'regular', true),
    ('ELTE 225', 'Instrumentations',                        3, 2, 1, 2, 'regular', true),
    ('ELTE 226', 'Technical Report Writing',                2, 2, 0, 0, 'regular', true),
    ('ELTE 227', 'Legislations',                            2, 2, 0, 0, 'regular', true),
    ('ELTE 228', 'Industrial Psychology',                   2, 2, 0, 0, 'regular', true),
    ('STR 2',    'Summer Training (II): Field General Training',        5, 0, 0, 60, 'training', false),
    ('STR 3',    'Summer Training (III): Factories & Practical Training', 5, 0, 0, 60, 'training', false),
    -- المرحلة التخصصية
    ('ELTE 301', 'Data Base Management',                    2, 1, 0, 3, 'regular', true),
    ('ELTE 302', 'Electric Power & Machines',               3, 2, 1, 2, 'regular', true),
    ('ELTE 303', 'Microprocessor Systems',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 304', 'Control Systems (I)',                     3, 2, 1, 2, 'regular', true),
    ('ELTE 305', 'Control Systems (II)',                    3, 2, 1, 2, 'regular', true),
    ('ELTE 306', 'Electromagnetic Waves',                   3, 2, 1, 2, 'regular', true),
    ('ELTE 307', 'Optical Electronics',                     3, 2, 1, 2, 'regular', true),
    ('ELTE 308', 'Microwaves Electronic Engineering',       3, 2, 1, 2, 'regular', true),
    ('ELTE 309', 'Integrated Circuits',                     3, 2, 1, 2, 'regular', true),
    ('ELTE 310', 'Antennas & Waves Propagation',            3, 2, 1, 2, 'regular', true),
    ('ELTE 311', 'Communication Networks',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 312', 'Digital Communications',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 313', 'Optical Communication Systems',           3, 2, 2, 0, 'regular', true),
    ('ELTE 314', 'Satellite Communications',                3, 2, 1, 2, 'regular', true),
    ('ELTE 315', 'Mobile Phones Systems',                   3, 2, 2, 0, 'regular', true),
    ('ELTE 316', 'Radar Engineering Systems',               3, 2, 2, 0, 'regular', true),
    ('ELTE 317', 'Advanced Automatic Control',              3, 2, 1, 2, 'regular', true),
    ('ELTE 318', 'Industrial Electronics',                  3, 2, 1, 2, 'regular', true),
    ('ELTE 319', 'Robot Systems and Technology',            3, 2, 1, 2, 'regular', true),
    ('ELTE 320', 'Neuro Networks',                          3, 2, 2, 0, 'regular', true),
    ('ELTE 321', 'Expert Systems',                          3, 2, 2, 0, 'regular', true),
    ('ELTE 322', 'Artificial Intelligence',                 3, 2, 2, 0, 'regular', true),
    ('ELTE 323', 'Programmable Logic Controller',           3, 2, 2, 0, 'regular', true),
    ('ELTE 324', 'B.Sc. Project Premium',                   3, 0, 4, 0, 'project', true),
    ('ELTE 325', 'B.Sc. Project',                           5, 1, 3, 8, 'project', true),
    ('ELTE 326', 'Engineering Economics',                   2, 2, 1, 0, 'regular', true),
    ('ELTE 327', 'Feasibility Studies',                     2, 2, 0, 0, 'regular', true),
    ('ELTE 328', 'Environmental Impact of Communication Systems', 2, 2, 0, 0, 'regular', true),
    ('STR 4',    'Summer Training (IV): Field Training',   5, 0, 0, 60, 'training', false);

-- ---------- مجموعات الاختياري ----------
-- ملحوظة: جداول اللائحة بتكتب مواد الإنسانيات "Compulsory 4 credits" لكن فيها 6 ساعات،
-- والـ Prerequisite Chart بيعاملها كاختياري، فاتعاملت هنا كمجموعة اختياري حدها 4 ساعات
insert into elective_groups (program_id, code, name, phase, min_credits)
select p.id, g.code, g.name, g.phase::program_phase, g.min_credits
from programs p,
     (values ('PREP_BASIC', 'Basic Subjects (Elective)',       'preparatory', 2),
             ('PREP_HUM',   'Humanity & Language',             'preparatory', 4),
             ('BASIC_EL',   'Basic Subjects (Elective)',       'basic',       14),
             ('BASIC_HUM',  'Humanity & Language',             'basic',       4),
             ('SPEC_EL',    'Specialized Engineering (Elective)', 'specialized', 6),
             ('SPEC_HUM',   'Humanity & Language',             'specialized', 4)
     ) as g(code, name, phase, min_credits)
where p.code = 'COMM';

-- ---------- ربط المقررات بخطة البرنامج ----------
insert into program_courses (program_id, course_id, phase, requirement, elective_group_id)
select p.id, c.id, x.phase::program_phase, x.req::requirement_type, eg.id
from (values
    ('MATH 101','preparatory','compulsory',null), ('MATH 102','preparatory','compulsory',null),
    ('BENG 103','preparatory','compulsory',null), ('BENG 104','preparatory','compulsory',null),
    ('BENG 105','preparatory','compulsory',null), ('CHM 106','preparatory','compulsory',null),
    ('PHY 107','preparatory','compulsory',null),  ('PHY 108','preparatory','compulsory',null),
    ('COMP 109','preparatory','compulsory',null), ('BENG 110','preparatory','compulsory',null),
    ('BENG 111','preparatory','compulsory',null), ('STR 1','preparatory','compulsory',null),
    ('CHM 112','preparatory','elective','PREP_BASIC'), ('COMP 113','preparatory','elective','PREP_BASIC'),
    ('BENG 114','preparatory','elective','PREP_BASIC'),
    ('HUM 115','preparatory','elective','PREP_HUM'), ('LNG 116','preparatory','elective','PREP_HUM'),
    ('LNG 117','preparatory','elective','PREP_HUM'),

    ('ELTE 201','basic','compulsory',null), ('ELTE 202','basic','compulsory',null),
    ('ELTE 203','basic','compulsory',null), ('ELTE 204','basic','compulsory',null),
    ('ELTE 205','basic','compulsory',null), ('ELTE 206','basic','compulsory',null),
    ('ELTE 207','basic','compulsory',null), ('ELTE 208','basic','compulsory',null),
    ('ELTE 209','basic','compulsory',null), ('ELTE 210','basic','compulsory',null),
    ('ELTE 211','basic','compulsory',null), ('ELTE 212','basic','compulsory',null),
    ('ELTE 213','basic','compulsory',null), ('ELTE 214','basic','compulsory',null),
    ('ELTE 215','basic','compulsory',null), ('ELTE 216','basic','compulsory',null),
    ('ELTE 217','basic','compulsory',null), ('STR 2','basic','compulsory',null),
    ('STR 3','basic','compulsory',null),
    ('ELTE 218','basic','elective','BASIC_EL'), ('ELTE 219','basic','elective','BASIC_EL'),
    ('ELTE 220','basic','elective','BASIC_EL'), ('ELTE 221','basic','elective','BASIC_EL'),
    ('ELTE 222','basic','elective','BASIC_EL'), ('ELTE 223','basic','elective','BASIC_EL'),
    ('ELTE 224','basic','elective','BASIC_EL'), ('ELTE 225','basic','elective','BASIC_EL'),
    ('ELTE 226','basic','elective','BASIC_HUM'), ('ELTE 227','basic','elective','BASIC_HUM'),
    ('ELTE 228','basic','elective','BASIC_HUM'),

    ('ELTE 301','specialized','compulsory',null), ('ELTE 302','specialized','compulsory',null),
    ('ELTE 303','specialized','compulsory',null), ('ELTE 304','specialized','compulsory',null),
    ('ELTE 305','specialized','compulsory',null), ('ELTE 306','specialized','compulsory',null),
    ('ELTE 307','specialized','compulsory',null), ('ELTE 308','specialized','compulsory',null),
    ('ELTE 309','specialized','compulsory',null), ('ELTE 310','specialized','compulsory',null),
    ('ELTE 311','specialized','compulsory',null), ('ELTE 312','specialized','compulsory',null),
    ('ELTE 313','specialized','compulsory',null), ('ELTE 314','specialized','compulsory',null),
    ('ELTE 315','specialized','compulsory',null), ('ELTE 316','specialized','compulsory',null),
    ('ELTE 324','specialized','compulsory',null), ('ELTE 325','specialized','compulsory',null),
    ('STR 4','specialized','compulsory',null),
    ('ELTE 317','specialized','elective','SPEC_EL'), ('ELTE 318','specialized','elective','SPEC_EL'),
    ('ELTE 319','specialized','elective','SPEC_EL'), ('ELTE 320','specialized','elective','SPEC_EL'),
    ('ELTE 321','specialized','elective','SPEC_EL'), ('ELTE 322','specialized','elective','SPEC_EL'),
    ('ELTE 323','specialized','elective','SPEC_EL'),
    ('ELTE 326','specialized','elective','SPEC_HUM'), ('ELTE 327','specialized','elective','SPEC_HUM'),
    ('ELTE 328','specialized','elective','SPEC_HUM')
) as x(code, phase, req, grp)
join courses  c on c.code = x.code
join programs p on p.code = 'COMM'
left join elective_groups eg on eg.program_id = p.id and eg.code = x.grp;

-- ---------- المتطلبات السابقة (من جداول اللائحة) ----------
insert into course_prerequisites (course_id, prerequisite_id)
select c.id, pr.id
from (values
    ('MATH 102','MATH 101'), ('BENG 111','BENG 110'),
    ('CHM 112','CHM 106'),   ('COMP 113','COMP 109'), ('BENG 114','BENG 105'),
    ('LNG 117','LNG 116'),
    ('ELTE 201','MATH 102'), ('ELTE 202','ELTE 201'), ('ELTE 203','ELTE 202'),
    ('ELTE 204','BENG 104'), ('ELTE 206','ELTE 205'), ('ELTE 207','PHY 108'),
    ('ELTE 208','ELTE 202'), ('ELTE 209','PHY 108'),  ('ELTE 210','ELTE 209'),
    ('ELTE 211','ELTE 209'), ('ELTE 213','ELTE 210'), ('ELTE 214','ELTE 202'),
    ('ELTE 215','ELTE 214'), ('ELTE 216','ELTE 207'), ('ELTE 217','ELTE 213'),
    ('ELTE 218','ELTE 210'), ('ELTE 219','ELTE 206'), ('ELTE 221','ELTE 217'),
    ('ELTE 222','BENG 104'), ('ELTE 223','BENG 105'), ('ELTE 225','ELTE 211'),
    ('ELTE 303','ELTE 214'), ('ELTE 304','ELTE 202'), ('ELTE 305','ELTE 304'),
    ('ELTE 306','ELTE 216'), ('ELTE 308','ELTE 306'), ('ELTE 309','ELTE 217'),
    ('ELTE 310','ELTE 308'), ('ELTE 311','ELTE 312'), ('ELTE 312','ELTE 215'),
    ('ELTE 313','ELTE 307'),
    ('ELTE 317','ELTE 305'), ('ELTE 318','ELTE 217'), ('ELTE 323','ELTE 206'),
    ('ELTE 325','ELTE 324'),
    ('STR 2','STR 1'), ('STR 3','STR 2'), ('STR 4','STR 3')
    -- ⚠ الجدول بيقول كمان إن ELTE 307 متطلبها ELTE 313 → ده متطلب دائري مع السطر ('ELTE 313','ELTE 307')
    --   والـ Chart بيوضح إن 307 قبل 313، فاتشال. اتأكد من الكلية.
    -- ⚠ الـ Chart فيه أسهم مش موجودة في الجداول: BENG 103 → BENG 104 و PHY 107 → PHY 108
    --   لو الكلية أكدتها، شيل التعليق من السطرين دول:
    -- , ('BENG 104','BENG 103'), ('PHY 108','PHY 107')
) as x(course, prereq)
join courses c  on c.code  = x.course
join courses pr on pr.code = x.prereq;

-- ---------- فصل تجريبي: خريف 2026/2027 (مادة 7 و 13 و 14) ----------
insert into semesters (academic_year, term, starts_on, ends_on, registration_opens,
                       late_registration_end, add_deadline, drop_deadline, withdraw_deadline, is_current)
values ('2026/2027', 'fall',
        date '2026-10-10',                      -- بداية الدراسة
        date '2026-10-10' + 18 * 7,             -- 15 أسبوع دراسة + 3 امتحانات
        date '2026-10-10' - 21,                 -- التسجيل: 3 أسابيع قبل البداية
        date '2026-10-10',                      -- التسجيل المتأخر: أسبوع بعد الموعد
        date '2026-10-10' + 6,                  -- الإضافة: الأسبوع الأول
        date '2026-10-10' + 13,                 -- الحذف: لحد نهاية الأسبوع التاني
        date '2026-10-10' + 69,                 -- الانسحاب: أول 10 أسابيع
        true);

-- ---------- سكاشن تجريبية لمواد الفصل الأول (Freshman) ----------
insert into sections (course_id, semester_id, section_no, capacity)
select c.id, s.id, 1, 40
from courses c, semesters s
where s.is_current
  and c.code in ('MATH 101','BENG 103','BENG 105','PHY 107','BENG 110','COMP 109','HUM 115','LNG 116');

-- مواعيد بدون تعارض (الأحد = 0)
insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room)
select sec.id, m.day, m.st::time, m.en::time, m.kind::meeting_kind, m.room
from (values
    ('MATH 101', 0, '09:00', '10:40', 'lecture',  'A101'),
    ('MATH 101', 2, '09:00', '10:40', 'tutorial', 'A101'),
    ('BENG 103', 0, '11:00', '12:40', 'lecture',  'A102'),
    ('BENG 103', 2, '11:00', '12:40', 'tutorial', 'A102'),
    ('BENG 105', 1, '09:00', '10:40', 'lecture',  'B201'),
    ('BENG 105', 3, '09:00', '12:40', 'lab',      'Workshop'),
    ('PHY 107',  1, '11:00', '12:40', 'lecture',  'A103'),
    ('PHY 107',  3, '13:00', '14:40', 'tutorial', 'Lab P1'),
    ('BENG 110', 0, '13:00', '13:50', 'lecture',  'D1'),
    ('BENG 110', 4, '09:00', '11:40', 'lab',      'Drawing Hall'),
    ('COMP 109', 1, '13:00', '13:50', 'lecture',  'C1'),
    ('COMP 109', 4, '12:00', '13:40', 'lab',      'PC Lab 1'),
    ('HUM 115',  2, '13:00', '14:40', 'lecture',  'A104'),
    ('LNG 116',  2, '15:00', '16:40', 'lecture',  'A104')
) as m(code, day, st, en, kind, room)
join courses  c   on c.code = m.code
join sections sec on sec.course_id = c.id
join semesters sm on sm.id = sec.semester_id and sm.is_current;
