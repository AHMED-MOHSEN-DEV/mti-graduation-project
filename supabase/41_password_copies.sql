-- 41: كل حساب يغيّر كلمة سره، والنظام يحتفظ بنسخة مشفرة منها يقدر مسئول النظام يشوفها لو حد نسي.
--
-- ⚠️ تحذير: الاحتفاظ بكلمات سر قابلة للاسترجاع أضعف أمنيًا من الـ hash لوحده (طلب الكلية).
--    عشان كده: النسخة مشفرة (pgp_sym_encrypt) بمفتاح في Supabase Vault مش في الجدول،
--    والجدول في schema "private" مفيش لأي دور من أدوار الـ API صلاحية عليه،
--    والعرض لمسئول النظام بس، وكل عرض بيتسجل في private.password_reveals.
--
-- الحسابات الموجودة قبل الملف ده مالهاش نسخة لحد ما صاحبها يغيّرها أو مسئول النظام يعمل لها إعادة تعيين.

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists private.password_copies (
    user_id    uuid primary key references auth.users(id) on delete cascade,
    secret     bytea not null,
    updated_at timestamptz not null default now(),
    -- 'created' / 'reset' / 'changed'
    source     text not null
);

create table if not exists private.password_reveals (
    id          bigserial primary key,
    user_id     uuid,
    revealed_by uuid,
    revealed_at timestamptz not null default now()
);

-- المفتاح في الـ Vault، وبيتعمل أول مرة لوحده
create or replace function private.password_key()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare v_key text;
begin
    select decrypted_secret into v_key
      from vault.decrypted_secrets where name = 'password_copy_key';
    if v_key is null then
        perform vault.create_secret(
            encode(extensions.gen_random_bytes(32), 'hex'),
            'password_copy_key',
            'مفتاح تشفير نسخ كلمات السر (migration 41)');
        select decrypted_secret into v_key
          from vault.decrypted_secrets where name = 'password_copy_key';
    end if;
    return v_key;
end;
$$;

create or replace function private.save_password_copy(p_user uuid, p_password text, p_source text)
returns void
language sql
security definer
set search_path = ''
as $$
    insert into private.password_copies (user_id, secret, updated_at, source)
    values (p_user, extensions.pgp_sym_encrypt(p_password, private.password_key()), now(), p_source)
    on conflict (user_id) do update
        set secret = excluded.secret, updated_at = now(), source = excluded.source;
$$;

revoke all on all functions in schema private from public, anon, authenticated;

-- الحساب الجديد: نسخة من كلمة السر الأولى
do $$
declare v_def text; v_new text;
begin
    select pg_get_functiondef('public._create_user(text,text,user_role,integer,uuid,text,integer,text)'::regprocedure)
      into v_def;
    v_new := regexp_replace(v_def,
        '(\n\s*return query select ''ok'', v_id, v_pass;)',
        E'\n    perform private.save_password_copy(v_id, v_pass, ''created'');\\1');
    if v_new = v_def then raise exception '_create_user marker not found'; end if;
    execute v_new;
end $$;

-- إعادة التعيين من مسئول النظام: نسخة من الجديدة
create or replace function sm_reset_password(p_user uuid, p_password text default null)
returns table(result text, initial_password text)
language plpgsql
security definer
set search_path = public
as $$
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
    perform private.save_password_copy(p_user, v_pass, 'reset');
    return query select 'ok', v_pass;
end;
$$;

-- أي حساب يغيّر كلمة سره بعد ما يكتب الحالية
create or replace function change_my_password(p_current text, p_new text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare v_hash text;
begin
    if auth.uid() is null then return 'not_allowed'; end if;
    select encrypted_password into v_hash from auth.users where id = auth.uid();
    if v_hash is null or p_current is null
       or extensions.crypt(p_current, v_hash) <> v_hash then
        return 'wrong_password';
    end if;
    if p_new is null or length(p_new) < 6 then return 'weak_password'; end if;
    if p_new = p_current then return 'same_password'; end if;
    update auth.users
       set encrypted_password = extensions.crypt(p_new, extensions.gen_salt('bf')),
           updated_at = now()
     where id = auth.uid();
    perform private.save_password_copy(auth.uid(), p_new, 'changed');
    return 'ok';
end;
$$;

-- مسئول النظام يشوف كلمة سر حساب (لو ليه نسخة)، والعرض بيتسجل
create or replace function sm_reveal_password(p_user uuid)
returns table(result text, password text, updated_at timestamptz, source text)
language plpgsql
security definer
set search_path = public
as $$
declare v_row private.password_copies%rowtype;
begin
    if not is_system_manager() then
        return query select 'not_allowed', null::text, null::timestamptz, null::text; return;
    end if;
    if not exists (select 1 from profiles where id = p_user) then
        return query select 'user_not_found', null::text, null::timestamptz, null::text; return;
    end if;
    select * into v_row from private.password_copies where user_id = p_user;
    if not found then
        return query select 'no_copy', null::text, null::timestamptz, null::text; return;
    end if;
    insert into private.password_reveals (user_id, revealed_by) values (p_user, auth.uid());
    return query select 'ok',
        extensions.pgp_sym_decrypt(v_row.secret, private.password_key()),
        v_row.updated_at, v_row.source;
end;
$$;

revoke execute on function change_my_password(text, text) from public, anon;
revoke execute on function sm_reveal_password(uuid) from public, anon;
revoke execute on function sm_reset_password(uuid, text) from public, anon;
grant execute on function change_my_password(text, text) to authenticated;
grant execute on function sm_reveal_password(uuid) to authenticated;
grant execute on function sm_reset_password(uuid, text) to authenticated;
