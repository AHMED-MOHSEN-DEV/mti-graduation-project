-- =====================================================================
-- 31_role_accounts_and_first_students.sql — حساب لكل دور باسم واضح + أول طالبين حقيقيين
--
-- الكود (اللي بيتكتب في شاشة الدخول) هو اسم الدور نفسه، والاسم الظاهر بيقول الدور كمان:
--   sysmanager   مسئول النظام
--   admin        الأدمن (شئون التعليم)
--   coordinator  منسق برنامج الاتصالات
--   advisor      المرشد الأكاديمي
--   instructor   عضو هيئة التدريس
-- والطالبين: 103052 إبراهيم هاني إبراهيم، و 100640 يوسف خالد صبري (برنامج الاتصالات لائحة 2007،
-- ومرشدهم حساب advisor). البرنامج بيتغير من شاشة الحسابات طول ما الطالب معندوش درجات.
--
-- كلمات السر عشوائية وبتظهر مرة واحدة في نتيجة الاستعلام (عمود initial_password): انسخها قبل ما تقفل.
-- الأسماء بتتعدل بعدين من شاشة الحسابات (مسئول النظام).
-- شغّله مرة واحدة من SQL editor في Supabase. لو كود موجود بالفعل صفه بيرجع code_exists ومبيتغيرش.
-- =====================================================================

with staff as materialized (
    select a.ord, a.code, a.name, a.role, r.result, r.created_id, r.initial_password
    from (values
        (1, 'sysmanager',  'مسئول النظام',              'system_manager'),
        (2, 'admin',       'الأدمن (شئون التعليم)',      'admin'),
        (3, 'coordinator', 'منسق برنامج الاتصالات',      'coordinator'),
        (4, 'advisor',     'المرشد الأكاديمي',           'advisor'),
        (5, 'instructor',  'عضو هيئة التدريس',           'instructor')
    ) a(ord, code, name, role)
    cross join lateral _create_user(a.code, a.name, a.role::user_role, null, null, null, null, null) r
),
students_new as materialized (
    select a.ord, a.code, a.name, 'student' as role, r.result, r.created_id, r.initial_password
    from (values
        (6, '103052', 'إبراهيم هاني إبراهيم'),
        (7, '100640', 'يوسف خالد صبري')
    ) a(ord, code, name)
    cross join lateral _create_user(
        a.code, a.name, 'student'::user_role,
        (select id from programs where code = 'COMM'),
        coalesce((select created_id from staff where code = 'advisor'),
                 (select id from profiles where university_code = 'advisor')),
        null, null, null) r
)
select ord, code, name, role, result, initial_password from staff
union all
select ord, code, name, role, result, initial_password from students_new
order by ord;
