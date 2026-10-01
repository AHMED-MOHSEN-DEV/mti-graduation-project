-- =====================================================================
-- 12_demo_sections_all_courses.sql — سكاشن تجريبية لباقي مواد الخطة (بيانات تطوير فقط)
-- قبل كده كان مطروح 14 مادة إعدادي بس، فالطالب اللي عدّى الإعدادي ملقاش حاجة يسجلها.
-- هنا كل مادة ملهاش سكشن في الترم الحالي بتاخد سكشن واحد، ما عدا التدريب الصيفي.
-- المواعيد: مواد نفس السنة والترم مش بتتعارض مع بعض (محاضرة + تمارين لكل مادة)،
-- لكن ممكن تتعارض مع مواد سنة تانية، وده مقصود عشان حالة التعارض تظهر.
-- =====================================================================
with new_sections as (
    insert into sections (course_id, semester_id, section_no, capacity)
    select c.id, sm.id, 1, 40
    from courses c
    join semesters sm on sm.is_current
    where c.kind <> 'training'
      and exists (select 1 from program_courses pc where pc.course_id = c.id)
      and not exists (select 1 from sections s where s.course_id = c.id and s.semester_id = sm.id)
    returning id, course_id
),
slots as (
    -- ترتيب المادة جوه السنة والترم بتوعها (0, 1, 2, ...)
    select ns.id as section_id,
           (row_number() over (partition by pc.plan_year, pc.plan_term, pc.phase order by c.code) - 1)::int as i,
           coalesce(pc.plan_year, 5) as y
    from new_sections ns
    join courses c on c.id = ns.course_id
    join lateral (select * from program_courses p where p.course_id = c.id limit 1) pc on true
)
insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room)
-- المحاضرة: الأحد..الخميس 09:00، وبعد خامس مادة 11:00
select section_id, i % 5,
       (time '09:00' + (i / 5) * interval '2 hours'),
       (time '10:40' + (i / 5) * interval '2 hours'),
       'lecture'::meeting_kind, 'H' || (y * 100 + i + 1)
from slots
union all
-- التمارين: بعد المحاضرة بيومين 13:00، وبعد خامس مادة 15:00
select section_id, (i + 2) % 5,
       (time '13:00' + (i / 5) * interval '2 hours'),
       (time '14:40' + (i / 5) * interval '2 hours'),
       'tutorial'::meeting_kind, 'H' || (y * 100 + i + 1)
from slots;
