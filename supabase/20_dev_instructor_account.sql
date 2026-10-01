-- =====================================================================
-- 20_dev_instructor_account.sql — حساب تجريبي لعضو هيئة التدريس (للتطوير فقط)
-- الكود 90005 وكلمة السر نفس باقي الحسابات التجريبية. بيتعين على 4 شعب في الفصل الحالي
-- ومواعيدهم مش بتتعارض. متشغلوش على نسخة الجامعة الحقيقية؛ هناك الأدمن بيعمل
-- حساب المدرس ويعينه على شعبه من التطبيق.
-- =====================================================================
select * from _create_user('90005', 'عضو هيئة تدريس (تجريبي)', 'instructor',
                           null, null, null, null, 'Test@12345')
where not exists (select 1 from profiles where university_code = '90005');

update sections s
set instructor_id = (select id from profiles where university_code = '90005')
from courses c, semesters sm
where c.id = s.course_id and sm.id = s.semester_id and sm.is_current
  and s.section_no = 1 and c.code in ('ELTE 310', 'ELTE 313', 'ELTE 325', 'ELTE 328')
  and exists (select 1 from profiles where university_code = '90005');
