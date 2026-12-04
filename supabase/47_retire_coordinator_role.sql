-- 47: مفيش دور منفصل لمنسق البرنامج (2026-12-04): الاعتماد النهائي للكنترول (الأدمن).
-- مسار الطلب زي ما هو: ... ← المرشد ← pending_coordinator (بانتظار اعتماد الكنترول) ← approved.
-- حسابات coordinator اتحولت admin، وقيمة الـ enum فضلت عشان الداتا القديمة بس (زي instructor في 37).
-- إنشاء أو استيراد حساب بدور coordinator بيترفض invalid_role.

update profiles set role = 'admin' where role = 'coordinator';
-- برامج المنسق كانت بتحدد نطاقه؛ الأدمن بيشوف الكل (المعيد بس اللي ليه برامج)
delete from staff_programs sp
where not exists (select 1 from profiles p where p.id = sp.user_id and p.role = 'assistant');

-- حماية: مفيش حساب يتعمل بدور اتلغى حتى لو حد عدّل الجدول مباشرة
alter table profiles drop constraint if exists profiles_role_active;
alter table profiles add constraint profiles_role_active check (role not in ('coordinator', 'instructor'));

do $$
declare
    v_def text;
    v_new text;
    v_pat text;
    f record;
begin
    for f in
        select * from (values
            -- إشعار الطالب، والطلب بيوصل للكنترول (الأدمن) بدل المنسق
            ('advisor_decide', $p$في انتظار اعتماد منسق البرنامج\.$p$,
             $r$في انتظار اعتماد الكنترول.$r$),
            ('advisor_decide', $p$waiting for the program coordinator''s approval\.$p$,
             $r$waiting for final approval by the registration office.$r$),
            ('advisor_decide', $p$where role = 'coordinator' loop$p$,
             $r$where role = 'admin' loop$r$),
            ('coordinator_decide', $p$'منسق البرنامج رفض طلب التسجيل\.'$p$,
             $r$'الكنترول رفض طلب التسجيل.'$r$),
            ('coordinator_decide', $p$'The program coordinator rejected the registration request\.'$p$,
             $r$'The registration office rejected the registration request.'$r$),
            -- الإنشاء والاستيراد: coordinator مش دور متاح
            ('sm_create_user', $p$return query select \* from _create_user\($p$,
             $r$if p_role = 'coordinator' then
        return query select 'invalid_role', null::uuid, null::text;
        return;
    end if;
    return query select * from _create_user($r$),
            ('_imp_user', $p$if v_role_t not in \('student', 'advisor', 'coordinator', 'admin'\) then$p$,
             $r$if v_role_t not in ('student', 'advisor', 'admin') then$r$),
            ('sm_import_users', $p$if v_role_t not in \('student', 'advisor', 'coordinator', 'admin'\) then$p$,
             $r$if v_role_t not in ('student', 'advisor', 'admin') then$r$),
            -- برامج الموظف بقت للمعيد بس
            ('sm_set_staff_programs', $p$not in \('coordinator', 'assistant'\) then return 'not_a_coordinator'; end if;$p$,
             $r$is distinct from 'assistant' then return 'not_an_assistant'; end if;$r$)
        ) as t(fn, pattern, repl)
    loop
        select pg_get_functiondef(p.oid) into v_def
        from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = f.fn;
        v_pat := replace(f.pattern, ' ', '\s+');
        if v_def is null or v_def !~ v_pat then
            raise exception 'marker not found in %: %', f.fn, f.pattern;
        end if;
        v_new := regexp_replace(v_def, v_pat, f.repl, 'g');
        execute v_new;
    end loop;
end;
$$;

-- إصلاح: استيراد الحسابات كان بيقع (record "v_res" is not assigned yet) لو أول صف مرفوض قبل ما يتعمل
-- (دور غلط أو برنامج مش موجود)، بدل ما يرجّع رقم الصف وسببه.
do $$
declare
    v_def text;
    v_new text;
    f record;
begin
    select pg_get_functiondef('sm_import_users'::regproc) into v_def;
    v_new := v_def;
    for f in
        select * from (values
            ($p$    v_result  text;$p$, $r$    v_result  text;
    v_pw      text;$r$),
            ($p$            v_result := null;$p$, $r$            v_result := null;
            v_pw := null;$r$),
            ($p$                v_result := v_res.result;$p$, $r$                v_result := v_res.result;
                v_pw := v_res.initial_password;$r$),
            ($p$case when v_result = 'ok' then v_res.initial_password end$p$,
             $r$case when v_result = 'ok' then v_pw end$r$)
        ) as t(marker, repl)
    loop
        if position(f.marker in v_new) = 0 then
            raise exception 'marker not found in sm_import_users: %', f.marker;
        end if;
        v_new := replace(v_new, f.marker, f.repl);
    end loop;
    execute v_new;
end;
$$;
