-- =====================================================================
-- 05_revoke_anon_rpc.sql — مفيش أي function تتنادي من غير تسجيل دخول
-- (اتطبق على Supabase بعد ما الـ security advisor نبّه عليه)
-- =====================================================================
revoke execute on all functions in schema public from anon, public;
alter default privileges in schema public revoke execute on functions from anon, public;
