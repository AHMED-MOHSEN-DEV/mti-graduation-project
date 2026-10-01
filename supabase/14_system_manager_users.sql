-- =====================================================================
-- 14_system_manager_users.sql — صلاحيات مسئول النظام (system_manager) وإدارة الحسابات
--
-- 1) مسئول النظام يعمل كل اللي يعمله الأدمن (is_admin) وزيادة
-- 2) إضافة الطلاب والموظفين: حساب Auth + profile + student في خطوة واحدة، من غير
--    ما التطبيق يلمس service_role (الدالة security definer بتكتب في auth.users مباشرة)
-- 3) استيراد جماعي من ملف (CSV) في transaction واحدة: يا الكل يتضاف يا ولا حاجة
-- الإيميل بيتكوّن من الكود: <code>@mti.edu.eg (نفس AuthRepository.emailFromCode)
-- =====================================================================

-- ---------- 1) المساعدات ----------
create or replace function is_admin()
returns boolean language sql stable security definer set search_path = public as $$
    select coalesce(current_user_role() in ('admin', 'system_manager'), false);
$$;

create or replace function is_system_manager()
returns boolean language sql stable security definer set search_path = public as $$
    select coalesce(current_user_role() = 'system_manager', false);
$$;

-- كل مكان كان بيشيك على 'admin' بقى يشيك على is_admin() (أدمن أو مسئول نظام).
-- بنعدّل الـ functions والـ policies الموجودة بدل ما نكتبها تاني، وبنتأكد في الآخر
-- إن مفيش شيك قديم فاضل.
do $$
declare
    f      record;
    pol    record;
    v_def  text;
    v_new  text;
    v_using text;
    v_check text;
begin
    for f in
        select p.oid, p.proname
        from pg_proc p join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'public' and p.prokind = 'f'
          and p.proname not in ('is_admin', 'is_system_manager', 'current_user_role')
          and p.prosrc ~ 'current_user_role\(\)[^;]*''admin'''
    loop
        v_def := pg_get_functiondef(f.oid);
        v_new := v_def;
        v_new := replace(v_new, 'current_user_role() is distinct from ''admin''', 'not is_admin()');
        v_new := replace(v_new, 'current_user_role() <> ''admin''', 'not is_admin()');
        v_new := replace(v_new, 'current_user_role() not in (''admin'', ''coordinator'')',
                                'not (is_admin() or current_user_role() = ''coordinator'')');
        v_new := replace(v_new, 'current_user_role() not in (''coordinator'', ''admin'')',
                                'not (is_admin() or current_user_role() = ''coordinator'')');
        v_new := replace(v_new, 'current_user_role() in (''admin'', ''coordinator'')',
                                '(is_admin() or current_user_role() = ''coordinator'')');
        v_new := replace(v_new, 'current_user_role() in (''coordinator'', ''admin'')',
                                '(is_admin() or current_user_role() = ''coordinator'')');
        if v_new = v_def then
            raise exception 'unhandled admin check in function %', f.proname;
        end if;
        execute v_new;
    end loop;

    for pol in
        select schemaname, tablename, policyname, qual, with_check
        from pg_policies
        where schemaname = 'public'
          and (coalesce(qual, '') like '%''admin''::user_role%'
               or coalesce(with_check, '') like '%''admin''::user_role%')
    loop
        v_using := replace(pol.qual, 'current_user_role() = ''admin''::user_role', 'is_admin()');
        v_check := replace(pol.with_check, 'current_user_role() = ''admin''::user_role', 'is_admin()');
        execute format('alter policy %I on %I.%I%s%s', pol.policyname, pol.schemaname, pol.tablename,
                       case when v_using is not null then ' using (' || v_using || ')' else '' end,
                       case when v_check is not null then ' with check (' || v_check || ')' else '' end);
    end loop;

    if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
               where n.nspname = 'public' and p.prokind = 'f'
                 and p.proname not in ('is_admin', 'is_system_manager', 'current_user_role')
                 and p.prosrc ~ 'current_user_role\(\)[^;]*''admin''') then
        raise exception 'some functions still check the admin role directly';
    end if;
    if exists (select 1 from pg_policies where schemaname = 'public'
               and (coalesce(qual, '') like '%''admin''::user_role%'
                    or coalesce(with_check, '') like '%''admin''::user_role%')) then
        raise exception 'some policies still check the admin role directly';
    end if;
end $$;

-- ---------- 2) إنشاء حساب ----------
create or replace function _random_password()
returns text language plpgsql volatile set search_path = public as $$
declare
    v_alphabet constant text := 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789';
    v_bytes    bytea := extensions.gen_random_bytes(10);
    v_out      text := '';
begin
    for i in 0..9 loop
        v_out := v_out || substr(v_alphabet, 1 + (get_byte(v_bytes, i) % length(v_alphabet)), 1);
    end loop;
    return v_out;
end;
$$;

-- الأكواد: ok / invalid_code / invalid_name / weak_password / program_required /
--          program_not_found / advisor_not_found / code_exists / semester_not_found
create or replace function _create_user(
    p_code text, p_name text, p_role user_role, p_program int, p_advisor uuid,
    p_phone text, p_admission int, p_password text)
returns table (result text, created_id uuid, initial_password text)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := lower(trim(coalesce(p_code, '')));
    v_name   text := trim(coalesce(p_name, ''));
    v_pass   text := nullif(p_password, '');
    v_email  text;
    v_id     uuid := gen_random_uuid();
    v_result text := 'ok';
    v_adm    int  := p_admission;
begin
    v_email := v_code || '@mti.edu.eg';

    if v_code !~ '^[a-z0-9]{3,30}$' then v_result := 'invalid_code';
    elsif v_name = '' then v_result := 'invalid_name';
    elsif v_pass is not null and length(v_pass) < 6 then v_result := 'weak_password';
    elsif p_role = 'student' and p_program is null then v_result := 'program_required';
    elsif p_program is not null and not exists (select 1 from programs where id = p_program) then
        v_result := 'program_not_found';
    elsif p_advisor is not null and not exists (select 1 from profiles where id = p_advisor and role = 'advisor') then
        v_result := 'advisor_not_found';
    elsif exists (select 1 from profiles where lower(university_code) = v_code)
          or exists (select 1 from auth.users where lower(email) = v_email) then
        v_result := 'code_exists';
    elsif v_adm is not null and not exists (select 1 from semesters where id = v_adm) then
        v_result := 'semester_not_found';
    end if;

    if v_result <> 'ok' then
        return query select v_result, null::uuid, null::text;
        return;
    end if;

    v_pass := coalesce(v_pass, _random_password());

    insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
        raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
        confirmation_token, recovery_token, email_change_token_new, email_change)
    values (
        '00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated', v_email,
        extensions.crypt(v_pass, extensions.gen_salt('bf')), now(),
        '{"provider":"email","providers":["email"]}', '{}', now(), now(),
        '', '', '', '');

    insert into auth.identities (provider_id, user_id, identity_data, provider,
                                 last_sign_in_at, created_at, updated_at)
    values (v_id::text, v_id,
            jsonb_build_object('sub', v_id::text, 'email', v_email, 'email_verified', true),
            'email', now(), now(), now());

    insert into profiles (id, role, university_code, full_name, phone)
    values (v_id, p_role, v_code, v_name, nullif(trim(coalesce(p_phone, '')), ''));

    if p_role = 'student' then
        v_adm := coalesce(v_adm, (select id from semesters where is_current));
        insert into students (id, program_id, advisor_id, admission_semester)
        values (v_id, p_program, p_advisor, v_adm);
    end if;

    return query select 'ok', v_id, v_pass;
end;
$$;

-- حساب واحد. كلمة السر لو اتسابت فاضية بتتولّد عشوائي وبترجع مرة واحدة بس.
create or replace function sm_create_user(
    p_code text, p_name text, p_role user_role default 'student',
    p_program int default null, p_advisor uuid default null,
    p_phone text default null, p_password text default null)
returns table (result text, created_id uuid, initial_password text)
language plpgsql security definer set search_path = public as $$
begin
    if not is_system_manager() then
        return query select 'not_allowed', null::uuid, null::text;
        return;
    end if;
    return query select * from _create_user(p_code, p_name, p_role, p_program, p_advisor,
                                            p_phone, null, p_password);
end;
$$;

-- استيراد جماعي: p_rows = [{code, name, role?, program?, advisor?, phone?, password?}]
-- program = كود البرنامج (COMM)، و advisor = الكود الجامعي للمرشد.
-- لو أي صف فيه مشكلة ولا حاجة بتتضاف (applied = false) والمشاكل بترجع لكل صف.
-- p_dry_run = true بيجرّب من غير ما يضيف حاجة.
create or replace function sm_import_users(p_rows jsonb, p_dry_run boolean default false)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_row     jsonb;
    v_n       int := 0;
    v_failed  int := 0;
    v_results jsonb := '[]'::jsonb;
    v_applied boolean := true;
    v_role    user_role;
    v_role_t  text;
    v_prog    int;
    v_prog_t  text;
    v_adv     uuid;
    v_adv_t   text;
    v_res     record;
    v_result  text;
begin
    if not is_system_manager() then return jsonb_build_object('result', 'not_allowed'); end if;
    if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) = 0 then
        return jsonb_build_object('result', 'empty');
    end if;
    if jsonb_array_length(p_rows) > 3000 then return jsonb_build_object('result', 'too_many'); end if;

    begin
        for v_row in select * from jsonb_array_elements(p_rows) loop
            v_n := v_n + 1;
            v_result := null;
            v_role_t := lower(trim(coalesce(v_row->>'role', 'student')));
            v_prog_t := trim(coalesce(v_row->>'program', ''));
            v_adv_t  := lower(trim(coalesce(v_row->>'advisor', '')));
            v_prog := null;
            v_adv := null;

            if v_role_t = '' then v_role_t := 'student'; end if;
            if v_role_t not in ('student', 'advisor', 'coordinator', 'admin', 'instructor') then
                v_result := 'invalid_role';
            else
                v_role := v_role_t::user_role;
            end if;

            if v_result is null and v_prog_t <> '' then
                select id into v_prog from programs where lower(code) = lower(v_prog_t);
                if v_prog is null then v_result := 'program_not_found'; end if;
            end if;
            if v_result is null and v_adv_t <> '' then
                select id into v_adv from profiles where lower(university_code) = v_adv_t and role = 'advisor';
                if v_adv is null then v_result := 'advisor_not_found'; end if;
            end if;

            if v_result is null then
                select * into v_res from _create_user(v_row->>'code', v_row->>'name', v_role, v_prog, v_adv,
                                                      v_row->>'phone', null, v_row->>'password');
                v_result := v_res.result;
            end if;

            if v_result <> 'ok' then v_failed := v_failed + 1; end if;
            v_results := v_results || jsonb_build_object(
                'row', v_n,
                'code', lower(trim(coalesce(v_row->>'code', ''))),
                'name', trim(coalesce(v_row->>'name', '')),
                'result', v_result,
                'password', case when v_result = 'ok' then v_res.initial_password end);
        end loop;

        if p_dry_run or v_failed > 0 then raise exception 'rollback_import'; end if;
    exception when raise_exception then
        if sqlerrm <> 'rollback_import' then raise; end if;
        v_applied := false;
    end;

    -- كلمات السر مبتتعرضش لو مفيش حاجة اتضافت فعلًا
    if not v_applied then
        select coalesce(jsonb_agg(r - 'password' order by (r->>'row')::int), '[]'::jsonb)
        into v_results from jsonb_array_elements(v_results) r;
    end if;

    return jsonb_build_object('result', 'ok', 'applied', v_applied, 'dry_run', p_dry_run,
                              'total', v_n, 'failed', v_failed, 'rows', v_results);
end;
$$;

-- ---------- 3) تعديل وعرض الحسابات ----------
-- الأكواد: ok / not_allowed / user_not_found / invalid_name / invalid_status /
--          not_a_student / program_not_found / advisor_not_found / has_records
-- كل البارامترات null = من غير تغيير. p_clear_advisor = true بيشيل المرشد.
-- البرنامج مينفعش يتغير لو الطالب عنده سجل أو تسجيلات.
create or replace function sm_update_user(
    p_user uuid, p_name text default null, p_phone text default null,
    p_program int default null, p_advisor uuid default null,
    p_clear_advisor boolean default false, p_status text default null)
returns text language plpgsql security definer set search_path = public as $$
declare
    v_role user_role;
    v_cur  int;
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    select role into v_role from profiles where id = p_user;
    if not found then return 'user_not_found'; end if;
    if p_name is not null and trim(p_name) = '' then return 'invalid_name'; end if;

    if v_role <> 'student' then
        if p_program is not null or p_advisor is not null or p_clear_advisor or p_status is not null then
            return 'not_a_student';
        end if;
    else
        if p_status is not null
           and p_status not in ('active', 'postponed', 'withdrawn', 'dismissed', 'graduated') then
            return 'invalid_status';
        end if;
        if p_advisor is not null
           and not exists (select 1 from profiles where id = p_advisor and role = 'advisor') then
            return 'advisor_not_found';
        end if;
        if p_program is not null then
            if not exists (select 1 from programs where id = p_program) then return 'program_not_found'; end if;
            select program_id into v_cur from students where id = p_user;
            if p_program <> v_cur and (exists (select 1 from course_attempts where student_id = p_user)
                                       or exists (select 1 from enrollments where student_id = p_user)) then
                return 'has_records';
            end if;
        end if;
        update students set
            program_id = coalesce(p_program, program_id),
            advisor_id = case when p_clear_advisor then null else coalesce(p_advisor, advisor_id) end,
            status     = coalesce(p_status, status)
        where id = p_user;
    end if;

    update profiles set
        full_name = coalesce(nullif(trim(p_name), ''), full_name),
        phone     = case when p_phone is null then phone else nullif(trim(p_phone), '') end
    where id = p_user;
    return 'ok';
end;
$$;

-- الأكواد: ok / not_allowed / user_not_found / weak_password
create or replace function sm_reset_password(p_user uuid, p_password text default null)
returns table (result text, initial_password text)
language plpgsql security definer set search_path = public as $$
declare v_pass text := nullif(p_password, '');
begin
    if not is_system_manager() then
        return query select 'not_allowed', null::text; return;
    end if;
    if not exists (select 1 from profiles where id = p_user) then
        return query select 'user_not_found', null::text; return;
    end if;
    if v_pass is not null and length(v_pass) < 6 then
        return query select 'weak_password', null::text; return;
    end if;
    v_pass := coalesce(v_pass, _random_password());
    update auth.users set encrypted_password = extensions.crypt(v_pass, extensions.gen_salt('bf')),
                          updated_at = now()
    where id = p_user;
    return query select 'ok', v_pass;
end;
$$;

-- كل الحسابات (طلاب وموظفين) ومعاها بيانات الطالب
create or replace function sm_list_users()
returns table (
    id uuid, university_code text, full_name text, role user_role, phone text,
    status text, program_id int, program_code text, advisor_id uuid, advisor_name text,
    admission_semester int, record_count bigint
)
language plpgsql stable security definer set search_path = public as $$
begin
    if not is_system_manager() then raise exception 'not_allowed'; end if;
    return query
    select p.id, p.university_code, p.full_name, p.role, p.phone,
           st.status, st.program_id, pr.code, st.advisor_id, adv.full_name, st.admission_semester,
           case when st.id is null then 0::bigint
                else (select count(*) from course_attempts a where a.student_id = st.id)
                   + (select count(*) from enrollments e where e.student_id = st.id) end
    from profiles p
    left join students st on st.id = p.id
    left join programs pr on pr.id = st.program_id
    left join profiles adv on adv.id = st.advisor_id
    order by (p.role = 'student'), p.role, p.university_code;
end;
$$;

-- ---------- الصلاحيات ----------
-- is_admin / is_system_manager بتتنادى من جوه الـ RLS policies، فلازم authenticated يقدر ينفذها
-- (زي current_user_role و is_staff). الباقي داخلي.
revoke execute on function is_admin(), is_system_manager() from public, anon;
revoke execute on function _random_password(),
    _create_user(text, text, user_role, int, uuid, text, int, text)
    from public, anon, authenticated;
grant execute on function
    sm_create_user(text, text, user_role, int, uuid, text, text),
    sm_import_users(jsonb, boolean),
    sm_update_user(uuid, text, text, int, uuid, boolean, text),
    sm_reset_password(uuid, text),
    sm_list_users()
    to authenticated;
revoke execute on function
    sm_create_user(text, text, user_role, int, uuid, text, text),
    sm_import_users(jsonb, boolean),
    sm_update_user(uuid, text, text, int, uuid, boolean, text),
    sm_reset_password(uuid, text),
    sm_list_users()
    from public, anon;
