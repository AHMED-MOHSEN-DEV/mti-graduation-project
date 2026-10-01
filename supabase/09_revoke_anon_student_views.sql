-- =====================================================================
-- 09_revoke_anon_student_views.sql
-- Supabase بيدي الـ anon صلاحية تلقائيًا على أي function جديدة،
-- فلازم أي function جديدة يتعملها revoke زي كده
-- =====================================================================
revoke execute on function my_offered_sections(), my_registration() from public, anon;
