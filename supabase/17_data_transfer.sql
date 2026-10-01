-- =====================================================================
-- 17_data_transfer.sql — نقل بيانات الجامعة: تصدير نسخة كاملة واستيرادها
--
-- 1) sm_export_data: نسخة JSON فيها اللوائح والبرامج والمواد والخطط والمتطلبات والفصول
--    والحسابات والدرجات. كل الروابط بالأكواد مش بالأرقام الداخلية، فتنفع تتنقل لأي نسخة تانية.
--    كلمات السر مبتتصدّرش (محفوظة مشفرة ومينفعش ترجع). حسابات مسئول النظام مبتتصدّرش.
-- 2) sm_import_package: بيستورد النسخة دي (أو جزء منها) في transaction واحدة. بيعمل إضافة أو تعديل
--    بالأكواد، فيتشغّل أكتر من مرة من غير ما يكرر. الحسابات الموجودة بتتسيب زي ما هي، والجديدة
--    بتتعمل بكلمة سر عشوائية بتظهر مرة واحدة. أي صف فيه مشكلة = ولا حاجة بتتضاف.
-- 3) sm_import_rows: نفس الفكرة لملف CSV واحد (مواد، خطة، متطلبات، فصول، درجات...)
--    عشان تبني برنامج جديد أو تدخل سجلات الطلاب من Excel.
-- =====================================================================

-- ---------- قراءة آمنة لقيم الـ JSON ----------
create or replace function _jtext(r jsonb, k text) returns text
language sql immutable set search_path = public as $$
    select nullif(trim(coalesce(r->>k, '')), '');
$$;

create or replace function _jint(r jsonb, k text) returns int
language plpgsql immutable set search_path = public as $$
begin
    return nullif(trim(coalesce(r->>k, '')), '')::int;
exception when others then
    return null;
end;
$$;

create or replace function _jnum(r jsonb, k text) returns numeric
language plpgsql immutable set search_path = public as $$
begin
    return nullif(replace(trim(coalesce(r->>k, '')), ',', '.'), '')::numeric;
exception when others then
    return null;
end;
$$;

create or replace function _jdate(r jsonb, k text) returns date
language plpgsql immutable set search_path = public as $$
begin
    return nullif(trim(coalesce(r->>k, '')), '')::date;
exception when others then
    return null;
end;
$$;

-- فاضي = القيمة الافتراضية، وغير المفهوم = null
create or replace function _jbool(r jsonb, k text, p_default boolean) returns boolean
language sql immutable set search_path = public as $$
    select case lower(trim(coalesce(r->>k, '')))
        when '' then p_default
        when 'true' then true when 't' then true when '1' then true when 'yes' then true when 'نعم' then true
        when 'false' then false when 'f' then false when '0' then false when 'no' then false when 'لا' then false
        else null end;
$$;

create or replace function _norm_course_code(p text) returns text
language sql immutable set search_path = public as $$
    select upper(regexp_replace(trim(coalesce(p, '')), '\s+', ' ', 'g'));
$$;

-- فصل دراسي بالسنة والترم؛ لو مش موجود بيتعمل بمواعيد افتراضية (عشان درجات السنين اللي فاتت)
create or replace function _ensure_semester(p_year text, p_term text) returns int
language plpgsql security definer set search_path = public as $$
declare
    v_year text := trim(coalesce(p_year, ''));
    v_term text := lower(trim(coalesce(p_term, '')));
    v_y    int;
    v_id   int;
    v_start date;
    v_weeks int; v_opens int; v_add int; v_drop int; v_wd int;
begin
    if v_year !~ '^\d{4}/\d{4}$' then return null; end if;
    if split_part(v_year, '/', 2)::int <> split_part(v_year, '/', 1)::int + 1 then return null; end if;
    v_term := case v_term when 'خريف' then 'fall' when 'ربيع' then 'spring' when 'صيف' then 'summer' else v_term end;
    if v_term not in ('fall', 'spring', 'summer') then return null; end if;

    select id into v_id from semesters where academic_year = v_year and term = v_term::term_type;
    if found then return v_id; end if;

    v_y := split_part(v_year, '/', 1)::int;
    if v_term = 'fall' then
        v_start := make_date(v_y, 10, 1);      v_weeks := 18; v_opens := 21; v_add := 6; v_drop := 13; v_wd := 69;
    elsif v_term = 'spring' then
        v_start := make_date(v_y + 1, 2, 15);  v_weeks := 18; v_opens := 7;  v_add := 6; v_drop := 13; v_wd := 69;
    else
        v_start := make_date(v_y + 1, 7, 1);   v_weeks := 8;  v_opens := 7;  v_add := 2; v_drop := 6;  v_wd := 34;
    end if;
    insert into semesters (academic_year, term, starts_on, ends_on, registration_opens,
                           late_registration_end, add_deadline, drop_deadline, withdraw_deadline)
    values (v_year, v_term::term_type, v_start, v_start + v_weeks * 7, v_start - v_opens, v_start,
            v_start + v_add, v_start + v_drop, v_start + v_wd)
    returning id into v_id;
    return v_id;
end;
$$;

-- ---------- استيراد صف واحد، لكل نوع بيانات ----------
-- كل واحدة بترجع {result, key, label, password?}. result = ok أو كود الرفض.

create or replace function _imp_regulation(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_code text := upper(coalesce(_jtext(r, 'code'), ''));
    v_id   int;
    v_res  record;
begin
    select id into v_id from regulations where code = v_code;
    select * into v_res from sm_save_regulation(v_id, v_code, _jtext(r, 'name_ar'), _jtext(r, 'name_en'),
        _jint(r, 'effective_year'), coalesce(_jint(r, 'max_credits_default'), 18),
        coalesce(_jint(r, 'max_credits_high'), 21), coalesce(_jnum(r, 'high_gpa_threshold'), 3.0),
        coalesce(_jint(r, 'max_credits_summer'), 9));
    return jsonb_build_object('result', v_res.result, 'key', v_code, 'label', _jtext(r, 'name_ar'));
end;
$$;

create or replace function _imp_program(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(coalesce(_jtext(r, 'code'), ''));
    v_reg    int;
    v_id     int;
    v_result text;
begin
    select id into v_reg from regulations where code = upper(coalesce(_jtext(r, 'regulation'), ''));
    select id into v_id from programs where code = v_code;
    if v_reg is null then
        v_result := 'regulation_not_found';
    else
        select s.result into v_result from sm_save_program(v_id, v_reg, v_code, _jtext(r, 'name_ar'),
            _jtext(r, 'name_en'), _jint(r, 'total_credits'), coalesce(_jint(r, 'max_main_terms'), 20),
            _jint(r, 'min_credits_per_term')) s;
    end if;
    return jsonb_build_object('result', v_result, 'key', v_code, 'label', _jtext(r, 'name_ar'));
end;
$$;

create or replace function _imp_group(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(coalesce(_jtext(r, 'code'), ''));
    v_prog   int;
    v_id     int;
    v_result text;
begin
    select id into v_prog from programs where code = upper(coalesce(_jtext(r, 'program'), ''));
    select id into v_id from elective_groups where program_id = v_prog and code = v_code;
    if v_prog is null then
        v_result := 'program_not_found';
    else
        select s.result into v_result from sm_save_elective_group(v_id, v_prog, v_code, _jtext(r, 'name'),
            lower(_jtext(r, 'phase')), _jint(r, 'min_credits')) s;
    end if;
    return jsonb_build_object('result', v_result, 'key', upper(coalesce(_jtext(r, 'program'), '')) || '/' || v_code,
                              'label', _jtext(r, 'name'));
end;
$$;

create or replace function _imp_course(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_code text := _norm_course_code(r->>'code');
    v_id   int;
    v_res  record;
begin
    select id into v_id from courses where code = v_code;
    select * into v_res from sm_save_course(v_id, v_code, _jtext(r, 'title'), _jint(r, 'credits'),
        coalesce(_jint(r, 'lecture'), 0), coalesce(_jint(r, 'exercise'), 0), coalesce(_jint(r, 'lab'), 0),
        lower(coalesce(_jtext(r, 'kind'), 'regular')), _jbool(r, 'counts_in_gpa', true));
    return jsonb_build_object('result', v_res.result, 'key', v_code, 'label', _jtext(r, 'title'));
end;
$$;

create or replace function _imp_plan(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_prog_code text := upper(coalesce(_jtext(r, 'program'), ''));
    v_course_code text := _norm_course_code(r->>'course');
    v_prog   int;
    v_course int;
    v_group  int;
    v_year   int := _jint(r, 'year');
    v_term   int := _jint(r, 'term');
    v_phase  text;
    v_req    text;
    v_result text;
begin
    select id into v_prog from programs where code = v_prog_code;
    select id into v_course from courses where code = v_course_code;
    if v_prog is null then v_result := 'program_not_found';
    elsif v_course is null then v_result := 'course_not_found';
    elsif _jtext(r, 'group') is not null and not exists (
            select 1 from elective_groups where program_id = v_prog and code = upper(_jtext(r, 'group'))) then
        v_result := 'group_not_found';
    else
        select id into v_group from elective_groups
        where program_id = v_prog and code = upper(coalesce(_jtext(r, 'group'), ''));
        v_phase := coalesce(lower(_jtext(r, 'phase')),
                            case when v_year is null then null when v_year = 0 then 'preparatory'
                                 when v_year <= 2 then 'basic' else 'specialized' end);
        v_req := coalesce(lower(_jtext(r, 'requirement')),
                          case when v_group is null then 'compulsory' else 'elective' end);
        v_result := sm_set_plan_course(v_prog, v_course, v_phase, v_req, v_group, v_year, v_term);
    end if;
    return jsonb_build_object('result', v_result, 'key', v_prog_code || ' / ' || v_course_code, 'label', '');
end;
$$;

create or replace function _imp_prerequisite(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_course_code text := _norm_course_code(r->>'course');
    v_pre_code    text := _norm_course_code(r->>'prerequisite');
    v_course int;
    v_pre    int;
    v_grade  text := upper(coalesce(_jtext(r, 'min_grade'), 'D'));
    v_result text;
begin
    select id into v_course from courses where code = v_course_code;
    select id into v_pre from courses where code = v_pre_code;
    if v_course is null or v_pre is null then
        v_result := 'course_not_found';
    else
        v_result := admin_add_prerequisite(v_course, v_pre, v_grade);
        -- موجود بالفعل: بنحدّث التقدير بس عشان الاستيراد يتكرر من غير مشاكل
        if v_result = 'already_exists' then
            v_result := admin_update_prerequisite_grade(v_course, v_pre, v_grade);
        end if;
    end if;
    return jsonb_build_object('result', v_result, 'key', v_course_code || ' ← ' || v_pre_code, 'label', '');
end;
$$;

create or replace function _imp_semester(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_year   text := trim(coalesce(r->>'academic_year', ''));
    v_term   text := lower(trim(coalesce(r->>'term', '')));
    v_id     int;
    v_result text := 'ok';
begin
    v_id := _ensure_semester(v_year, v_term);
    if v_id is null then
        v_result := 'invalid_semester';
    else
        update semesters set
            starts_on = coalesce(_jdate(r, 'starts_on'), starts_on),
            ends_on = coalesce(_jdate(r, 'ends_on'), ends_on),
            registration_opens = coalesce(_jdate(r, 'registration_opens'), registration_opens),
            late_registration_end = coalesce(_jdate(r, 'late_registration_end'), late_registration_end),
            add_deadline = coalesce(_jdate(r, 'add_deadline'), add_deadline),
            drop_deadline = coalesce(_jdate(r, 'drop_deadline'), drop_deadline),
            withdraw_deadline = coalesce(_jdate(r, 'withdraw_deadline'), withdraw_deadline)
        where id = v_id;
        if _jbool(r, 'is_current', false) then
            update semesters set is_current = false where is_current and id <> v_id;
            update semesters set is_current = true where id = v_id;
        end if;
    end if;
    return jsonb_build_object('result', v_result, 'key', v_year || ' ' || v_term, 'label', '');
end;
$$;

create or replace function _imp_user(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_code    text := lower(trim(coalesce(r->>'code', '')));
    v_role_t  text := lower(coalesce(_jtext(r, 'role'), 'student'));
    v_prog_t  text := _jtext(r, 'program');
    v_adv_t   text := lower(coalesce(_jtext(r, 'advisor'), ''));
    v_status  text := lower(_jtext(r, 'status'));
    v_role    user_role;
    v_prog    int;
    v_adv     uuid;
    v_adm     int;
    v_res     record;
    v_pass    text;
    v_result  text;
begin
    -- الحساب الموجود بيتسيب زي ما هو
    if exists (select 1 from profiles where lower(university_code) = v_code) then
        return jsonb_build_object('result', 'ok', 'key', v_code, 'label', trim(coalesce(r->>'name', '')));
    end if;

    if v_role_t not in ('student', 'advisor', 'coordinator', 'admin', 'instructor') then
        v_result := 'invalid_role';
    elsif v_status is not null and v_status not in ('active', 'postponed', 'withdrawn', 'dismissed', 'graduated') then
        v_result := 'invalid_status';
    else
        v_role := v_role_t::user_role;
        if v_prog_t is not null then
            select id into v_prog from programs where code = upper(v_prog_t);
            if v_prog is null then v_result := 'program_not_found'; end if;
        end if;
        if v_result is null and v_adv_t <> '' then
            select id into v_adv from profiles where lower(university_code) = v_adv_t and role = 'advisor';
            if v_adv is null then v_result := 'advisor_not_found'; end if;
        end if;
        if v_result is null and _jtext(r, 'admission_year') is not null then
            v_adm := _ensure_semester(r->>'admission_year', coalesce(r->>'admission_term', 'fall'));
            if v_adm is null then v_result := 'invalid_semester'; end if;
        end if;
    end if;

    if v_result is null then
        select * into v_res from _create_user(r->>'code', r->>'name', v_role, v_prog, v_adv,
                                              r->>'phone', v_adm, r->>'password');
        v_result := v_res.result;
        v_pass := v_res.initial_password;
        if v_result = 'ok' and v_role = 'student' and v_status is not null then
            update students set status = v_status where id = v_res.created_id;
        end if;
    end if;
    return jsonb_build_object('result', v_result, 'key', v_code, 'label', trim(coalesce(r->>'name', '')),
                              'password', v_pass);
end;
$$;

create or replace function _imp_grade(r jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_stu_code    text := lower(trim(coalesce(r->>'student', '')));
    v_course_code text := _norm_course_code(r->>'course');
    v_grade       text := upper(coalesce(_jtext(r, 'grade'), ''));
    v_stu    uuid;
    v_course int;
    v_sem    int;
    v_result text := 'ok';
begin
    select p.id into v_stu from profiles p join students s on s.id = p.id
    where lower(p.university_code) = v_stu_code;
    select id into v_course from courses where code = v_course_code;
    v_sem := _ensure_semester(r->>'year', r->>'term');

    if v_stu is null then v_result := 'student_not_found';
    elsif v_course is null then v_result := 'course_not_found';
    elsif not exists (select 1 from program_courses pc join students s on s.program_id = pc.program_id
                      where s.id = v_stu and pc.course_id = v_course) then v_result := 'not_in_study_plan';
    elsif v_sem is null then v_result := 'invalid_semester';
    elsif not exists (select 1 from grade_scale where letter = v_grade) then v_result := 'invalid_grade';
    else
        insert into course_attempts (student_id, course_id, semester_id, grade, percent, is_improvement)
        values (v_stu, v_course, v_sem, v_grade, _jnum(r, 'percent'),
                coalesce(_jbool(r, 'is_improvement', null),
                         exists (select 1 from course_attempts a join grade_scale g on g.letter = a.grade
                                 where a.student_id = v_stu and a.course_id = v_course
                                   and a.semester_id <> v_sem and g.is_passing)))
        on conflict (student_id, course_id, semester_id) do update
            set grade = excluded.grade, percent = coalesce(excluded.percent, course_attempts.percent);
    end if;
    return jsonb_build_object('result', v_result, 'key', v_stu_code || ' / ' || v_course_code,
                              'label', coalesce(r->>'year', '') || ' ' || coalesce(r->>'term', ''));
end;
$$;

-- بيمشي على صفوف نوع واحد. صف بيفشل بخطأ غير متوقع مبيوقفش الباقي (بيتسجل كـ error).
-- p_keep_ok = false: بنرجّع الصفوف الفاشلة وصفوف كلمات السر بس.
create or replace function _import_rows(p_kind text, p_rows jsonb, p_keep_ok boolean)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_row    jsonb;
    v_n      int := 0;
    v_failed int := 0;
    v_out    jsonb := '[]'::jsonb;
    v_res    jsonb;
    v_result text;
begin
    for v_row in select * from jsonb_array_elements(p_rows) loop
        v_n := v_n + 1;
        begin
            v_res := case p_kind
                when 'regulations'    then _imp_regulation(v_row)
                when 'programs'       then _imp_program(v_row)
                when 'elective_groups' then _imp_group(v_row)
                when 'courses'        then _imp_course(v_row)
                when 'plan'           then _imp_plan(v_row)
                when 'prerequisites'  then _imp_prerequisite(v_row)
                when 'semesters'      then _imp_semester(v_row)
                when 'users'          then _imp_user(v_row)
                when 'grades'         then _imp_grade(v_row)
            end;
        exception when others then
            v_res := jsonb_build_object('result', 'error', 'key', '', 'label', sqlerrm);
        end;
        v_result := coalesce(v_res->>'result', 'error');
        if v_result <> 'ok' then v_failed := v_failed + 1; end if;
        if p_keep_ok or v_result <> 'ok' or nullif(v_res->>'password', '') is not null then
            v_out := v_out || jsonb_build_object(
                'row', v_n, 'code', coalesce(v_res->>'key', ''), 'name', coalesce(v_res->>'label', ''),
                'result', v_result, 'password', nullif(v_res->>'password', ''));
        end if;
    end loop;
    return jsonb_build_object('total', v_n, 'failed', v_failed, 'rows', v_out);
end;
$$;

-- ---------- الواجهات اللي التطبيق بينادي عليها ----------
-- النوع: regulations / programs / elective_groups / courses / plan / prerequisites /
--        semesters / users / grades
-- الرد: {result, applied, dry_run, total, failed, rows}. result = ok أو
--       not_allowed / invalid_kind / empty / too_many
create or replace function sm_import_rows(p_kind text, p_rows jsonb, p_dry_run boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_out     jsonb;
    v_applied boolean := true;
begin
    if not is_system_manager() then return jsonb_build_object('result', 'not_allowed'); end if;
    if p_kind not in ('regulations', 'programs', 'elective_groups', 'courses', 'plan',
                      'prerequisites', 'semesters', 'users', 'grades') then
        return jsonb_build_object('result', 'invalid_kind');
    end if;
    if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) = 0 then
        return jsonb_build_object('result', 'empty');
    end if;
    if jsonb_array_length(p_rows) > 20000 then return jsonb_build_object('result', 'too_many'); end if;

    begin
        v_out := _import_rows(p_kind, p_rows, true);
        if p_dry_run or (v_out->>'failed')::int > 0 then raise exception 'rollback_import'; end if;
    exception when raise_exception then
        if sqlerrm <> 'rollback_import' then raise; end if;
        v_applied := false;
    end;

    -- كلمات السر مبتتعرضش لو مفيش حاجة اتضافت فعلًا
    if not v_applied then
        select jsonb_set(v_out, '{rows}', coalesce(jsonb_agg(r - 'password' order by (r->>'row')::int), '[]'::jsonb))
        into v_out from jsonb_array_elements(v_out->'rows') r;
    end if;
    return jsonb_build_object('result', 'ok', 'applied', v_applied, 'dry_run', p_dry_run,
                              'total', (v_out->>'total')::int, 'failed', (v_out->>'failed')::int,
                              'rows', v_out->'rows');
end;
$$;

-- النسخة الكاملة. الأقسام الموجودة في الملف بس هي اللي بتتستورد، بالترتيب ده.
create or replace function sm_import_package(p_payload jsonb, p_dry_run boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_kind     text;
    v_section  jsonb;
    v_sections jsonb := '{}'::jsonb;
    v_rows     jsonb := '[]'::jsonb;
    v_total    int := 0;
    v_failed   int := 0;
    v_applied  boolean := true;
begin
    if not is_system_manager() then return jsonb_build_object('result', 'not_allowed'); end if;
    if jsonb_typeof(p_payload) is distinct from 'object'
       or p_payload->>'format' is distinct from 'mti-registration-export'
       or p_payload->>'version' is distinct from '1' then
        return jsonb_build_object('result', 'invalid_package');
    end if;

    begin
        foreach v_kind in array array['regulations', 'programs', 'elective_groups', 'courses', 'plan',
                                      'prerequisites', 'semesters', 'users', 'grades'] loop
            if jsonb_typeof(p_payload->v_kind) = 'array' and jsonb_array_length(p_payload->v_kind) > 0 then
                v_section := _import_rows(v_kind, p_payload->v_kind, false);
                v_total := v_total + (v_section->>'total')::int;
                v_failed := v_failed + (v_section->>'failed')::int;
                v_sections := v_sections || jsonb_build_object(v_kind,
                    jsonb_build_object('total', v_section->'total', 'failed', v_section->'failed'));
                v_rows := v_rows || coalesce((
                    select jsonb_agg(r || jsonb_build_object('code', v_kind || ' · ' || (r->>'code')) order by (r->>'row')::int)
                    from jsonb_array_elements(v_section->'rows') r), '[]'::jsonb);
            end if;
        end loop;
        if p_dry_run or v_failed > 0 then raise exception 'rollback_import'; end if;
    exception when raise_exception then
        if sqlerrm <> 'rollback_import' then raise; end if;
        v_applied := false;
    end;

    if not v_applied then
        select coalesce(jsonb_agg(r - 'password'), '[]'::jsonb) into v_rows from jsonb_array_elements(v_rows) r;
    end if;
    return jsonb_build_object('result', 'ok', 'applied', v_applied, 'dry_run', p_dry_run,
                              'total', v_total, 'failed', v_failed, 'sections', v_sections, 'rows', v_rows);
end;
$$;

-- ---------- التصدير ----------
-- p_sections: catalog (لوائح، برامج، مجموعات، مواد، خطط، متطلبات، فصول)
--             users (الحسابات من غير كلمات السر ومن غير مسئولي النظام)
--             grades (سجل الدرجات)
create or replace function sm_export_data(p_sections text[] default array['catalog', 'users', 'grades'])
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
    r jsonb := jsonb_build_object('format', 'mti-registration-export', 'version', 1, 'exported_at', now());
begin
    if not is_system_manager() then raise exception 'not_allowed'; end if;

    if 'catalog' = any (p_sections) then
        r := r || jsonb_build_object(
            'regulations', (select coalesce(jsonb_agg(jsonb_build_object(
                    'code', g.code, 'name_ar', g.name_ar, 'name_en', g.name_en, 'effective_year', g.effective_year,
                    'max_credits_default', g.max_credits_default, 'max_credits_high', g.max_credits_high,
                    'high_gpa_threshold', g.high_gpa_threshold, 'max_credits_summer', g.max_credits_summer)
                    order by g.code), '[]'::jsonb) from regulations g),
            'programs', (select coalesce(jsonb_agg(jsonb_build_object(
                    'code', p.code, 'regulation', g.code, 'name_ar', p.name_ar, 'name_en', p.name_en,
                    'total_credits', p.total_credits, 'max_main_terms', p.max_main_terms,
                    'min_credits_per_term', p.min_credits_per_term) order by p.code), '[]'::jsonb)
                from programs p join regulations g on g.id = p.regulation_id),
            'elective_groups', (select coalesce(jsonb_agg(jsonb_build_object(
                    'program', p.code, 'code', e.code, 'name', e.name, 'phase', e.phase,
                    'min_credits', e.min_credits) order by p.code, e.code), '[]'::jsonb)
                from elective_groups e join programs p on p.id = e.program_id),
            'courses', (select coalesce(jsonb_agg(jsonb_build_object(
                    'code', c.code, 'title', c.title, 'credits', c.credits, 'lecture', c.lecture_hours,
                    'exercise', c.exercise_hours, 'lab', c.lab_hours, 'kind', c.kind,
                    'counts_in_gpa', c.counts_in_gpa) order by c.code), '[]'::jsonb) from courses c),
            'plan', (select coalesce(jsonb_agg(jsonb_build_object(
                    'program', p.code, 'course', c.code, 'year', pc.plan_year, 'term', pc.plan_term,
                    'phase', pc.phase, 'requirement', pc.requirement, 'group', e.code)
                    order by p.code, pc.plan_year nulls last, pc.plan_term, c.code), '[]'::jsonb)
                from program_courses pc join programs p on p.id = pc.program_id
                join courses c on c.id = pc.course_id
                left join elective_groups e on e.id = pc.elective_group_id),
            'prerequisites', (select coalesce(jsonb_agg(jsonb_build_object(
                    'course', c.code, 'prerequisite', x.code, 'min_grade', cp.min_grade)
                    order by c.code, x.code), '[]'::jsonb)
                from course_prerequisites cp join courses c on c.id = cp.course_id
                join courses x on x.id = cp.prerequisite_id),
            'semesters', (select coalesce(jsonb_agg(jsonb_build_object(
                    'academic_year', s.academic_year, 'term', s.term, 'starts_on', s.starts_on,
                    'ends_on', s.ends_on, 'registration_opens', s.registration_opens,
                    'late_registration_end', s.late_registration_end, 'add_deadline', s.add_deadline,
                    'drop_deadline', s.drop_deadline, 'withdraw_deadline', s.withdraw_deadline,
                    'is_current', s.is_current) order by s.starts_on), '[]'::jsonb) from semesters s));
    end if;

    if 'users' = any (p_sections) then
        r := r || jsonb_build_object('users', (
            select coalesce(jsonb_agg(jsonb_build_object(
                    'code', p.university_code, 'name', p.full_name, 'role', p.role, 'phone', p.phone,
                    'program', pr.code, 'advisor', adv.university_code,
                    'admission_year', sm.academic_year, 'admission_term', sm.term, 'status', st.status)
                    order by (p.role = 'student'), p.university_code), '[]'::jsonb)
            from profiles p
            left join students st on st.id = p.id
            left join programs pr on pr.id = st.program_id
            left join profiles adv on adv.id = st.advisor_id
            left join semesters sm on sm.id = st.admission_semester
            where p.role <> 'system_manager'));
    end if;

    if 'grades' = any (p_sections) then
        r := r || jsonb_build_object('grades', (
            select coalesce(jsonb_agg(jsonb_build_object(
                    'student', p.university_code, 'course', c.code, 'year', sm.academic_year,
                    'term', sm.term, 'grade', a.grade, 'percent', a.percent,
                    'is_improvement', a.is_improvement)
                    order by p.university_code, sm.starts_on, c.code), '[]'::jsonb)
            from course_attempts a
            join profiles p on p.id = a.student_id
            join courses c on c.id = a.course_id
            join semesters sm on sm.id = a.semester_id
            where a.grade is not null));
    end if;
    return r;
end;
$$;

-- ---------- الصلاحيات ----------
revoke execute on function _jtext(jsonb, text), _jint(jsonb, text), _jnum(jsonb, text), _jdate(jsonb, text),
    _jbool(jsonb, text, boolean), _norm_course_code(text), _ensure_semester(text, text),
    _imp_regulation(jsonb), _imp_program(jsonb), _imp_group(jsonb), _imp_course(jsonb), _imp_plan(jsonb),
    _imp_prerequisite(jsonb), _imp_semester(jsonb), _imp_user(jsonb), _imp_grade(jsonb),
    _import_rows(text, jsonb, boolean)
    from public, anon, authenticated;

grant execute on function sm_import_rows(text, jsonb, boolean), sm_import_package(jsonb, boolean),
    sm_export_data(text[]) to authenticated;
revoke execute on function sm_import_rows(text, jsonb, boolean), sm_import_package(jsonb, boolean),
    sm_export_data(text[]) from public, anon;
