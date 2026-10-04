-- =====================================================================
-- 26_bilingual_names_and_notifications.sql — أسماء وإشعارات بالعربي والإنجليزي
--
-- 1) loc_name(ar, en): بترجع الاسم الإنجليزي لو التطبيق باعت `Accept-Language: en`
--    (PostgREST بيحطه في request.headers)، وإلا العربي. والدوال اللي بترجع اسم برنامج أو لائحة
--    بقت بتستخدمها، فالتطبيق بيعرض الاسم بلغة المستخدم من غير ما يغيّر شكل أي RPC.
-- 2) الإشعارات: عمودين title_en و body_en جنب العربي. المستلم هو اللي بيحدد اللغة وقت العرض
--    (مش اللي عمل الحدث)، فبنخزن النسختين.
-- =====================================================================

create function loc_name(p_ar text, p_en text)
returns text language sql stable set search_path = public as $$
    select case
        when coalesce(nullif(current_setting('request.headers', true), '')::json ->> 'accept-language', '') ilike 'en%'
            then coalesce(nullif(p_en, ''), p_ar)
        else p_ar
    end;
$$;

revoke execute on function loc_name(text, text) from public, anon, authenticated;

-- أسماء البرامج واللوائح في الدوال اللي بترجعها للتطبيق
do $$
declare
    v_sig text;
    v_def text;
    v_new text;
begin
    foreach v_sig in array array[
        'public.admin_list_students()', 'public.advisor_requests()', 'public.advisor_students()',
        'public.coordinator_requests()', 'public.staff_warnings(integer)', 'public.my_scope()',
        'public.my_regulation()'
    ] loop
        v_def := pg_get_functiondef(v_sig::regprocedure);
        v_new := regexp_replace(v_def, '\m(\w+)\.name_ar\M', 'loc_name(\1.name_ar, \1.name_en)', 'g');
        if v_new = v_def then raise exception '% has no name_ar to localize', v_sig; end if;
        execute v_new;
    end loop;
end $$;

-- الإشعارات بلغتين
alter table notifications
    add column title_en text,
    add column body_en  text;

drop function notify(uuid, text, text);

create function notify(p_user uuid, p_title text, p_body text,
                       p_title_en text default null, p_body_en text default null)
returns void language sql security definer set search_path = public as $$
    insert into notifications (user_id, title, body, title_en, body_en)
    values (p_user, p_title, p_body, p_title_en, p_body_en);
$$;

revoke execute on function notify(uuid, text, text, text, text) from public, anon, authenticated;

do $$
declare
    v_def text;
    v_new text;
    v_sig text;
    d text;
begin
    -- رصد الدرجة (الأدمن والمدرس)
    foreach v_sig in array array['public.admin_set_grade(uuid, integer, integer, text)',
                                 'public.instructor_set_grade(integer, uuid, text)'] loop
        d := pg_get_functiondef(v_sig::regprocedure);
        v_new := replace(d,
            $a$perform notify(p_student, 'تم رصد درجة', 'تم رصد تقدير ' || p_grade || ' في مادة ' || v_code || '.');$a$,
            $b$perform notify(p_student, 'تم رصد درجة', 'تم رصد تقدير ' || p_grade || ' في مادة ' || v_code || '.',
                   'Grade recorded', 'A grade of ' || p_grade || ' was recorded in ' || v_code || '.');$b$);
        if v_new = d then raise exception '% notify not found', v_sig; end if;
        execute v_new;
    end loop;

    -- قرار المرشد
    v_def := pg_get_functiondef('public.advisor_decide(integer, boolean, text)'::regprocedure);
    v_new := replace(v_def,
        $a$perform notify(r.student_id, 'موافقة المرشد', 'المرشد وافق على طلبك، في انتظار اعتماد منسق البرنامج.');$a$,
        $b$perform notify(r.student_id, 'موافقة المرشد', 'المرشد وافق على طلبك، في انتظار اعتماد منسق البرنامج.',
                   'Advisor approved', 'Your advisor approved your request. It is waiting for the program coordinator''s approval.');$b$);
    if v_new = v_def then raise exception 'advisor_decide notify 1 not found'; end if;
    v_def := v_new;
    v_new := replace(v_def,
        $a$perform notify(c.id, 'طلب محتاج اعتماد', 'فيه طلب تسجيل وافق عليه المرشد.');$a$,
        $b$perform notify(c.id, 'طلب محتاج اعتماد', 'فيه طلب تسجيل وافق عليه المرشد.',
                   'Request needs approval', 'A registration request approved by the advisor is waiting for you.');$b$);
    if v_new = v_def then raise exception 'advisor_decide notify 2 not found'; end if;
    v_def := v_new;
    v_new := replace(v_def,
        $a$perform notify(r.student_id, 'تم رفض الطلب', coalesce(p_note, 'المرشد رفض طلب التسجيل.'));$a$,
        $b$perform notify(r.student_id, 'تم رفض الطلب', coalesce(p_note, 'المرشد رفض طلب التسجيل.'),
                   'Request rejected', coalesce(p_note, 'The advisor rejected the registration request.'));$b$);
    if v_new = v_def then raise exception 'advisor_decide notify 3 not found'; end if;
    execute v_new;

    -- قرار المنسق
    v_def := pg_get_functiondef('public.coordinator_decide(integer, boolean, text)'::regprocedure);
    v_new := replace(v_def,
        $a$perform notify(r.student_id, 'تم اعتماد التسجيل', 'تسجيلك اتعمد نهائيًا.');$a$,
        $b$perform notify(r.student_id, 'تم اعتماد التسجيل', 'تسجيلك اتعمد نهائيًا.',
                       'Registration approved', 'Your registration was finally approved.');$b$);
    if v_new = v_def then raise exception 'coordinator_decide notify 1 not found'; end if;
    v_def := v_new;
    v_new := replace(v_def,
        $a$perform notify(r.student_id, 'تم رفض الطلب', coalesce(p_note, 'منسق البرنامج رفض طلب التسجيل.'));$a$,
        $b$perform notify(r.student_id, 'تم رفض الطلب', coalesce(p_note, 'منسق البرنامج رفض طلب التسجيل.'),
                       'Request rejected', coalesce(p_note, 'The program coordinator rejected the registration request.'));$b$);
    if v_new = v_def then raise exception 'coordinator_decide notify 2 not found'; end if;
    execute v_new;

    -- قايمة الانتظار
    v_def := pg_get_functiondef('public.promote_waitlist(integer)'::regprocedure);
    v_new := regexp_replace(v_def,
        $a$perform notify\(w\.student_id, 'مكان فضي في سكشن',\s+'اتضافت المادة لطلبك من قائمة الانتظار\. ابعت الطلب للمرشد\.'\);$a$,
        $b$perform notify(w.student_id, 'مكان فضي في سكشن',
                           'اتضافت المادة لطلبك من قائمة الانتظار. ابعت الطلب للمرشد.',
                           'A seat opened in a section',
                           'The course was added to your request from the waitlist. Send the request to your advisor.');$b$);
    if v_new = v_def then raise exception 'promote_waitlist notify not found'; end if;
    execute v_new;

    -- تقديم الطلب
    v_def := pg_get_functiondef('public.submit_request()'::regprocedure);
    v_new := replace(v_def,
        $a$perform notify(v_advisor, 'طلب تسجيل جديد', 'فيه طالب بعت طلب تسجيل محتاج مراجعتك.');$a$,
        $b$perform notify(v_advisor, 'طلب تسجيل جديد', 'فيه طالب بعت طلب تسجيل محتاج مراجعتك.',
                       'New registration request', 'A student sent a registration request that needs your review.');$b$);
    if v_new = v_def then raise exception 'submit_request notify not found'; end if;
    execute v_new;
end $$;
