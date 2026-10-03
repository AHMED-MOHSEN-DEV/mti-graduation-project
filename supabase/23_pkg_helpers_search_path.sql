-- 23_pkg_helpers_search_path.sql — تثبيت search_path لدوال معالج اللائحة المساعدة (تنبيه Security Advisor)
alter function _pkg_row(int, text, text, text) set search_path = public;
alter function _pkg_phase(int) set search_path = public;
