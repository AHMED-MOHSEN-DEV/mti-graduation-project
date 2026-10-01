-- =====================================================================
-- 07_demo_sections.sql — سكاشن تجريبية إضافية (بيانات تطوير فقط)
-- عشان الواجهة تعرض كل الحالات:
--   مواد الترم التاني → مقفولة بسبب المتطلبات السابقة
--   CHM 106 → متاحة، لكن بتتعارض مع MATH 101 يوم الأحد 9:00
-- =====================================================================
insert into sections (course_id, semester_id, section_no, capacity)
select c.id, s.id, 1, 40
from courses c, semesters s
where s.is_current
  and c.code in ('MATH 102','BENG 104','PHY 108','CHM 106','BENG 111','COMP 113');

insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room)
select sec.id, m.day, m.st::time, m.en::time, m.kind::meeting_kind, m.room
from (values
    ('MATH 102', 1, '15:00', '16:40', 'lecture',  'A101'),
    ('MATH 102', 3, '15:00', '16:40', 'tutorial', 'A101'),
    ('BENG 104', 0, '15:00', '16:40', 'lecture',  'A102'),
    ('PHY 108',  4, '14:00', '15:40', 'lecture',  'A103'),
    ('CHM 106',  0, '09:00', '10:40', 'lecture',  'B105'),
    ('CHM 106',  4, '16:00', '16:50', 'lab',      'Chem Lab'),
    ('BENG 111', 4, '09:00', '11:40', 'lab',      'Drawing Hall'),
    ('COMP 113', 3, '15:00', '16:40', 'lab',      'PC Lab 2')
) as m(code, day, st, en, kind, room)
join courses  c   on c.code = m.code
join sections sec on sec.course_id = c.id and sec.section_no = 1
join semesters sm on sm.id = sec.semester_id and sm.is_current;
