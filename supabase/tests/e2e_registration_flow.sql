-- اختبار كامل من أول لائحة جديدة لحد اعتماد تسجيل طالب، على الداتابيز الحقيقية، وكل حاجة بترجع في الآخر
-- (raise exception). بيتشغل من SQL editor أو execute_sql، والنتيجة في رسالة الخطأ.
-- محتاج حسابات الأدوار (31_role_accounts_and_first_students.sql) وترم حالي مفتوح للإضافة.
--
-- 1) مسئول النظام: لائحة بخطتها (عدد مواد غلط → course_count_mismatch، ثم فحص، ثم إنشاء) ونشرها، وحساب طالب
-- 2) الأدمن: شعبتين ومواعيدهم في الترم الحالي، ورفع جدول (migration 42): مجموعة جديدة لـ TST 102 ميعادها متداخل مع TST 101
-- 3) الطالب: المواد المتاحة، إضافة، إرسال، والشعبة المتعارضة بتقول متعارضة مع إيه (conflicts_with)
-- 3t) المعيد (migration 39): الطالب لازم يختار معيد، المعيد بيرجّع الطلب بملاحظة ثم بيبعته للمرشد
-- 4) المرشد: بيشوف الطلب بملاحظاته (أولها ملاحظة المعيد) وملاحظة الطالب ويوافق  5) الكنترول (الأدمن): اعتماد نهائي (مفيش منسق من migration 47)  6) الطالب: approved والمواد enrolled
-- 7) الدكتور (هو المرشد؛ مفيش دور منفصل لعضو هيئة التدريس): كشف شعبته ورصد درجة
-- 8) عدد طلاب المرشد: لما يكمل، تعيين طالب جديد ليه بيترفض advisor_full، والتوزيع التلقائي بيلاقي مكان عند غيره
-- 9) الطالب بيغيّر كلمة سره ومسئول النظام بيشوف النسخة المحفوظة، وحذف حساب بتأكيد الكود (المقعد بيرجع)
-- وفي كل خطوة: الأدوار التانية بترجع not_allowed (مسئول النظام مبيعملش شعب ولا بيعتمد، الأدمن مبيعملش حسابات، ...)
--
-- النتيجة المتوقعة: كل السطور ok / not_allowed زي المكتوب جنبها، و status=approved في الآخر.

do $$
declare
    v_sm   uuid := (select id from profiles where role = 'system_manager' order by university_code limit 1);
    v_adm  uuid := (select id from profiles where role = 'admin' order by university_code limit 1);
    v_adv  uuid := (select id from profiles where role = 'advisor' order by university_code limit 1);
    v_ins  uuid := (select id from profiles where role = 'advisor' order by university_code limit 1);  -- الدكتور بيدرّس وبيرشد
    v_n    int;
    v_sem  int  := (select id from semesters where is_current);
    v_log  text := '';
    v_j    jsonb;
    v_t    text;
    v_reg  int; v_prog int; v_c1 int; v_c2 int; v_s1 int; v_s2 int;
    v_stu  uuid; v_req int; v_ta uuid;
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
    v_log := v_log || E'\n1e sm creates a section (not_allowed): ' || v_t
          || ', imports a timetable (not_allowed): ' || (admin_import_timetable(v_sem, '[{}]', true)->>'result')
          || ', edits a meeting (not_allowed): ' || (admin_edit_meeting(0, 0, '09:00', null, '{}')->>'result');
    select * into r from sm_create_user('99990001', 'طالب تجربة', 'student', v_prog, v_adv, null, 'Test#2026pass');
    v_stu := r.created_id;
    v_log := v_log || E'\n1f create student (ok): ' || r.result;
    select * into r from sm_create_user('99990009', 'معيد تجربة', 'assistant', null, null, null, 'Test#2026pass');
    v_ta := r.created_id;
    v_log := v_log || E'\n1g create a TA for the program (ok/ok): ' || r.result || '/' || sm_set_staff_programs(v_ta, array[v_prog]);

    perform set_config('request.jwt.claims', json_build_object('sub', v_adm, 'role', 'authenticated')::text, true);
    select result, saved_id into v_t, v_s1 from admin_save_section(null, v_sem, v_c1, 1, 30, v_ins);
    v_log := v_log || E'\n2a sections (ok/ok): ' || v_t;
    select result, saved_id into v_t, v_s2 from admin_save_section(null, v_sem, v_c2, 1, 30, v_ins);
    v_log := v_log || '/' || v_t || ' meetings (ok/ok): '
          || admin_set_section_meetings(v_s1, '[{"day":4,"start":"17:00","end":"18:40","kind":"lecture","room":"ZZ901"}]')
          || '/' || admin_set_section_meetings(v_s2, '[{"day":4,"start":"19:00","end":"20:40","kind":"lecture","room":"ZZ901"}]');
    v_log := v_log || E'\n2b admin creates an account (not_allowed): '
          || (select result from sm_create_user('99990002', 'x', 'student', v_prog, null, null, 'Test#2026pass'));
    v_t := '[{"group":"E2E-G","course":"E2E Course Two","kind":"محاضرة","day":"الخميس","start":"17:30 - 19:00","room":"ZZ902","staff":"Dr. E2E"},
             {"group":"E2E-G","course":"TST 102","kind":"lab","day":"Thursday","start":"17:00","end":"18:00","room":"ZZ901"},
             {"group":"E2E-G","course":"TST 999","day":"Thursday","start":"09:00","end":"10:00"}]';
    v_j := admin_import_timetable(v_sem, v_t::jsonb, true, false);
    v_log := v_log || E'\n2c timetable check: unknown course (course_not_found): '
          || (select string_agg(x->>'result', ',') from jsonb_array_elements(v_j->'rows') x);
    v_j := admin_import_timetable(v_sem, (v_t::jsonb - 2 - 1), false, false);
    v_log := v_log || E'\n2d timetable import (true, 1 new, 1 meeting): ' || (v_j->>'applied')
          || ', ' || (v_j->'sections'->'new_sections'->>'total') || ' new, '
          || (v_j->'sections'->'meetings'->>'total') || ' meeting';

    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n3a offered (all ok; TST 102 twice: its section + the imported E2E-G): ' || (select string_agg(code || '=' || coalesce(eligibility, 'ok'), ', ')
          from my_offered_sections() where course_id in (v_c1, v_c2));
    v_log := v_log || E'\n3b add (ok/ok, then already_registered): ' || add_course(v_s1) || '/' || add_course(v_s2) || ', ' || add_course(v_s1);
    v_log := v_log || E'\n3b2 the E2E-G section clashes with (["TST 101"]): ' || (select conflicts_with::text
          from my_offered_sections() where group_name = 'E2E-G');
    perform set_config('request.jwt.claims', json_build_object('sub', v_adm, 'role', 'authenticated')::text, true);
    -- تعديل ميعاد واحد من الجدول (migration 45): القاعة والدكتور بيمنعوا، والحفظ من غير تحذيرات بيحصل على طول
    -- (التحذيرات: group_conflict / staff_busy / students_clash / source_has_students، والحفظ معاها بـ p_force)
    v_log := v_log || E'\n3b3 edit one meeting: room of TST 101 (room_conflict), same doctor at that time (instructor_conflict): '
          || (admin_edit_meeting(v_s2, 4, '19:00', null, '{"day":4,"start":"17:30","end":"19:00","kind":"lecture","room":"ZZ901"}')->>'result')
          || ', ' || (admin_edit_meeting(v_s2, 4, '19:00', null, '{"day":4,"start":"17:30","end":"19:00","kind":"lecture","room":"ZZ903"}')->>'result')
          || E'\n3b4 move it to 20:00 (applied, no warnings): '
          || (admin_edit_meeting(v_s2, 4, '19:00', null, '{"day":4,"start":"20:00","end":"21:00","kind":"lab","room":"ZZ903","staff":"Dr. E2E"}')::text);
    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_j := my_registration();
    v_log := v_log || E'\n3c student approves own request (not_allowed): ' || coordinator_decide((v_j->'request'->>'id')::int, true, null);
    v_log := v_log || E'\n3d submit without a TA (assistant_required), TAs offered (99990009): '
          || submit_request('محتاج المادتين دول الترم ده')
          || ' ' || (select string_agg(university_code, ',') from my_assistants())
          || E'\n3d2 submit to the TA (ok): ' || submit_request('محتاج المادتين دول الترم ده', v_ta);
    v_req := (my_registration()->'request'->>'id')::int;
    v_log := v_log || E'\n3e other students visible (0): ' || (select count(*) from students where id <> v_stu);

    perform set_config('request.jwt.claims', json_build_object('sub', v_adv, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n3f advisor does not see it while with the TA (0): '
          || (select count(*) from advisor_requests() where request_id = v_req)
          || ', decides (wrong_status): ' || advisor_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_ta, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n3t1 TA sees it (1), returns without a note (note_required): '
          || (select count(*) from assistant_requests() where request_id = v_req) || ' '
          || assistant_decide(v_req, false, ' ')
          || E'\n3t2 TA returns it with a note (ok): ' || assistant_decide(v_req, false, 'شيل مادة وزوّد التانية');
    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_j := my_registration();
    v_log := v_log || E'\n3t3 student sees draft + the TA note: ' || (v_j->'request'->>'status') || ' / '
          || (v_j->'request'->>'assistant_note') || E'\n3t4 resubmits to the TA (ok): '
          || submit_request('محتاج المادتين دول الترم ده', v_ta);
    perform set_config('request.jwt.claims', json_build_object('sub', v_ta, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n3t5 TA forwards to the advisor (ok), twice (wrong_status): '
          || assistant_decide(v_req, true, 'تمام') || ' ' || assistant_decide(v_req, true, null);
    perform set_config('request.jwt.claims', json_build_object('sub', v_adv, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n4a advisor final approval (not_allowed): ' || coordinator_decide(v_req, true, null);
    select a.student_note, jsonb_array_length(a.notes) into v_t, v_n from advisor_requests() a where a.request_id = v_req;
    v_log := v_log || E'\n4a2 advisor sees the student note and the computed notes (note, assistant,may_graduate): '
          || coalesce(v_t, '-') || ' / '
          || (select string_agg(x->>'kind', ',') from advisor_requests() a, jsonb_array_elements(a.notes) x
              where a.request_id = v_req);
    v_log := v_log || E'\n4b advisor approves (ok): ' || advisor_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_sm, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n5a system manager final approval (not_allowed): ' || coordinator_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_adm, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n5b control (admin) gives final approval (ok): ' || coordinator_decide(v_req, true, null);

    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_j := my_registration();
    v_log := v_log || E'\n6 student (approved, enrolled): ' || (v_j->'request'->>'status') || ' '
          || (select string_agg((i->>'code') || ':' || (i->>'status'), ', ') from jsonb_array_elements(v_j->'items') i);

    perform set_config('request.jwt.claims', json_build_object('sub', v_ins, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n7 the doctor (advisor) teaches: roster (1) and grade (ok): '
          || (select count(*) from instructor_roster(v_s1)) || ' ' || instructor_set_grade(v_s1, v_stu, 'A');

    -- 8) عدد طلاب المرشد
    perform set_config('request.jwt.claims', json_build_object('sub', v_sm, 'role', 'authenticated')::text, true);
    select students into v_n from sm_advisor_loads() where advisor_id = v_adv;
    v_log := v_log || E'\n8a capacity below current load (capacity_below_assigned): '
          || sm_set_advisor_capacity(v_adv, greatest(v_n - 1, 0))
          || E'\n8b capacity = current load (ok): ' || sm_set_advisor_capacity(v_adv, v_n);
    v_log := v_log || E'\n8c new student to a full advisor (advisor_full): '
          || (select result from sm_create_user('99990003', 'طالب زيادة', 'student', v_prog, v_adv, null, 'Test#2026pass'));
    perform sm_create_user('99990004', 'طالب من غير مرشد', 'student', v_prog, null, null, 'Test#2026pass');
    v_j := sm_distribute_advisees(v_prog, true);
    v_log := v_log || E'\n8d distribute while every capped advisor is full (assigned 0, remaining 1): '
          || (v_j->>'assigned') || ' ' || (v_j->>'remaining');
    perform sm_set_advisor_capacity(v_adv, v_n + 1);
    v_j := sm_distribute_advisees(v_prog, false);
    v_log := v_log || E'\n8e after raising the cap by one (assigned 1 to advisor): '
          || (v_j->>'assigned') || ' ' || (v_j->'rows'->0->>'advisor_code');
    -- لستة طلاب بعينهم لدكتور (migration 38): كود غلط = ولا حاجة، والمرشد المليان بيرفض
    v_j := sm_assign_advisees(v_adv, array['99990001', 'zz-none'], false);
    v_log := v_log || E'\n8g a list with an unknown code (unknown_codes zz-none): '
          || (v_j->>'result') || ' ' || (v_j->'unknown'->>0);
    v_j := sm_assign_advisees(v_adv, array['99990001'], false);
    v_log := v_log || E'\n8h a student already with him (ok, already 1): '
          || (v_j->>'result') || ', ' || (v_j->>'already')
          || E'\n8i a new student to the full advisor (advisor_full): ';
    perform sm_create_user('99990005', 'طالب لستة', 'student', v_prog, null, null, 'Test#2026pass');
    v_log := v_log || (sm_assign_advisees(v_adv, array['99990005'], false)->>'result');
    perform set_config('request.jwt.claims', json_build_object('sub', v_adm, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n8f admin sets a capacity (not_allowed): ' || sm_set_advisor_capacity(v_adv, 5);


    -- 9) كلمة السر (migration 41) والحذف (migration 40)
    perform set_config('request.jwt.claims', json_build_object('sub', v_stu, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n9a student changes password: wrong current (wrong_password), then ok: '
          || change_my_password('nope', 'E2e#newpass') || ', ' || change_my_password('Test#2026pass', 'E2e#newpass');
    v_log := v_log || E'\n9b student reveals a password (not_allowed): ' || (select result from sm_reveal_password(v_stu));
    perform set_config('request.jwt.claims', json_build_object('sub', v_sm, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n9c system manager sees the new one (ok true): '
          || (select result || ' ' || (password = 'E2e#newpass')::text from sm_reveal_password(v_stu));
    perform set_config('request.jwt.claims', json_build_object('sub', v_adm, 'role', 'authenticated')::text, true);
    v_log := v_log || E'\n9d admin deletes an account (not_allowed): ' || sm_delete_user(v_stu, '99990001');
    perform set_config('request.jwt.claims', json_build_object('sub', v_sm, 'role', 'authenticated')::text, true);
    v_j := sm_user_delete_impact(v_stu);
    v_log := v_log || E'\n9e impact of the student (ok, grades 1, enrollments 2): '
          || (v_j->>'result') || ', ' || (v_j->>'grades') || ', ' || (v_j->>'enrollments');
    v_log := v_log || E'\n9f own account (cannot_delete_self), wrong code (confirm_mismatch): '
          || sm_delete_user(v_sm, 'sysmanager') || ', ' || sm_delete_user(v_stu, '99990009');
    select enrolled_count into v_n from sections where id = v_s1;
    v_log := v_log || E'\n9g delete the student and the TA (ok/ok), seat released (1 less): '
          || sm_delete_user(v_stu, '99990001') || '/' || sm_delete_user(v_ta, '99990009');
    -- سطر لوحده: الـ subquery في نفس الـ statement بيشوف الحالة قبل الحذف
    v_log := v_log || ', ' || v_n || '->' || (select enrolled_count from sections where id = v_s1)
          || ', left: ' || (select count(*) from profiles where id in (v_stu, v_ta));

    raise exception 'E2E RESULT (rolled back):%', v_log;
end;
$$;
