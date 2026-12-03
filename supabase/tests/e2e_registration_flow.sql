-- اختبار كامل من أول لائحة جديدة لحد اعتماد تسجيل طالب، على الداتابيز الحقيقية، وكل حاجة بترجع في الآخر
-- (raise exception). بيتشغل من SQL editor أو execute_sql، والنتيجة في رسالة الخطأ.
-- محتاج حسابات الأدوار (31_role_accounts_and_first_students.sql) وترم حالي مفتوح للإضافة.
--
-- 1) مسئول النظام: لائحة بخطتها (عدد مواد غلط → course_count_mismatch، ثم فحص، ثم إنشاء) ونشرها، وحساب طالب
-- 2) الأدمن: شعبتين ومواعيدهم في الترم الحالي
-- 3) الطالب: المواد المتاحة، إضافة، إرسال
-- 4) المرشد: موافقة  5) المنسق: اعتماد نهائي  6) الطالب: approved والمواد enrolled  7) المدرس: كشف ورصد درجة
-- وفي كل خطوة: الأدوار التانية بترجع not_allowed (مسئول النظام مبيعملش شعب ولا بيعتمد، الأدمن مبيعملش حسابات، ...)
--
-- النتيجة المتوقعة: كل السطور ok / not_allowed زي المكتوب جنبها، و status=approved في الآخر.

do $$
declare
    v_sm   uuid := (select id from profiles where university_code = 'sysmanager');
    v_adm  uuid := (select id from profiles where university_code = 'admin');
    v_adv  uuid := (select id from profiles where university_code = 'advisor');
    v_crd  uuid := (select id from profiles where university_code = 'coordinator');
    v_ins  uuid := (select id from profiles where university_code = 'instructor');
    v_sem  int  := (select id from semesters where is_current);
    v_log  text := '';
    v_j    jsonb;
    v_t    text;
    v_reg  int; v_prog int; v_c1 int; v_c2 int; v_s1 int; v_s2 int;
    v_stu  uuid; v_req int;
    v_rows jsonb := '[
      {"code":"TST 101","title":"E2E Course One","credits":"3","year":"1","term":"1"},
      {"code":"TST 102","title":"E2E Course Two","credits":"3","year":"1","term":"1"}]';
    v_regj jsonb := '{"code":"RTEST","name_ar":"لائحة تجربة","study_system":"credit_hours","course_count":2}';
    v_progj jsonb := '{"code":"TSTP","name_ar":"برنامج تجربة","name_en":"Test Program","total_credits":6}';
    r record;
begin
    set local role authenticated;

    perform set_config('request.jwt.claims', json_build_object('sub', v_sm, 'role', 'authenticated')::text, true);
    v_j := sm_create_regulation_package(jsonb_set(v_regj, '{course_count}', '3'), v_progj, v_rows, true);
    v_log := v_log || E'\n1a wrong count (course_count_mismatch): ' ||
        (select string_agg(x->>'result', ',') from jsonb_array_elements(v_j->'rows') x where x->>'result' <> 'ok');
    v_j := sm_create_regulation_package(v_regj, v_progj, v_rows, true);
    v_log := v_log || E'\n1b dry run (failed=0 applied=false): failed=' || (v_j->>'failed') || ' applied=' || (v_j->>'applied');
    v_j := sm_create_regulation_package(v_regj, v_progj, v_rows, false);
    v_log := v_log || E'\n1c create (true): ' || (v_j->>'applied');
    select id into v_reg from regulations where code = 'RTEST';
    select id into v_prog from programs where code = 'TSTP';
    select id into v_c1 from courses where code = 'TST 101';
    select id into v_c2 from courses where code = 'TST 102';
    v_log := v_log || E'\n1d publish (ok): ' || sm_set_regulation_published(v_reg, true);
    select result into v_t from admin_save_section(null, v_sem, v_c1, 1, 30, v_ins);
    v_log := v_log || E'\n1e sm creates a section (not_allowed): ' || v_t;
    select * into r from sm_create_user('99990001', 'طالب تجربة', 'student', v_prog, v_adv, null, 'Test#2026pass');
    v_stu := r.created_id;
    v_log := v_log || E'\n1f create student (ok): ' || r.result;

    perform set_config('request.jwt.claims', json_build_object('sub', v_adm, 'role', 'authenticated')::text, true);
    select result, saved_id into v_t, v_s1 from admin_save_section(null, v_sem, v_c1, 1, 30, v_ins);
    v_log := v_log || E'\n2a sections (ok/ok): ' || v_t;
    select result, saved_id into v_t, v_s2 from admin_save_section(null, v_sem, v_c2, 1, 30, v_ins);
    v_log := v_log || '/' || v_t || ' meetings (ok/ok): '
          || admin_set_section_meetings(v_s1, '[{"day":4,"start":"17:00","end":"18:40","kind":"lecture","room":"ZZ901"}]')
          || '/' || admin_set_section_meetings(v_s2, '[{"day":4,"start":"19:00","end":"20:40","kind":"lecture","room":"ZZ901"}]');
    v_log := v_log || E'\n2b admin creates an account (not_allowed): '
          || (select result from sm_create_user('99990002', 'x', 'student', v_prog, null, null, 'Test#2026pass'));

    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n3a offered (both ok): ' || (select string_agg(code || '=' || coalesce(eligibility, 'ok'), ', ')
          from my_offered_sections() where course_id in (v_c1, v_c2));
    v_log := v_log || E'\n3b add (ok/ok, then already_registered): ' || add_course(v_s1) || '/' || add_course(v_s2) || ', ' || add_course(v_s1);
    v_j := my_registration();
    v_log := v_log || E'\n3c student approves own request (not_allowed): ' || coordinator_decide((v_j->'request'->>'id')::int, true, null);
    v_log := v_log || E'\n3d submit (ok): ' || submit_request();
    v_req := (my_registration()->'request'->>'id')::int;
    v_log := v_log || E'\n3e other students visible (0): ' || (select count(*) from students where id <> v_stu);

    perform set_config('request.jwt.claims', json_build_object('sub', v_adv, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n4a advisor final approval (not_allowed): ' || coordinator_decide(v_req, true, null);
    v_log := v_log || E'\n4b advisor approves (ok): ' || advisor_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_sm, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n5a system manager final approval (not_allowed): ' || coordinator_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_crd, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n5b coordinator approves (ok): ' || coordinator_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_j := my_registration();
    v_log := v_log || E'\n6 student (approved, enrolled): ' || (v_j->'request'->>'status') || ' '
          || (select string_agg((i->>'code') || ':' || (i->>'status'), ', ') from jsonb_array_elements(v_j->'items') i);

    perform set_config('request.jwt.claims', json_build_object('sub', v_ins, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n7 instructor roster (1) and grade (ok): ' || (select count(*) from instructor_roster(v_s1))
          || ' ' || instructor_set_grade(v_s1, v_stu, 'A');

    raise exception 'E2E RESULT (rolled back):%', v_log;
end;
$$;
