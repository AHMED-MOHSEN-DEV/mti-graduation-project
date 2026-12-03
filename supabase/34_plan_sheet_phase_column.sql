-- 34: عمود "المرحلة" (phase) اختياري في ورقة خطة معالج اللائحة
--
-- قبل كده المرحلة كانت بتتحسب من السنة بس (0 إعدادي، 1-2 أساسي، 3-4 تخصصي، والفاضية = تخصصي).
-- في لائحة 2007 فيه مواد ومجموعات ملهاش سنة في استمارة الإرشاد (التدريب الصيفي، CHM 112، LNG 117...)
-- وهي إعدادي أو أساسي، فكانت بتتسجل تخصصي غلط. دلوقتي لو العمود موجود بيتاخد، ولو فاضي بترجع للسنة.
-- قيمة غير preparatory / basic / specialized بترجع invalid_phase للصف.

create or replace function _pkg_phase_of(p_phase text, p_year int)
returns text language sql immutable set search_path = public as $$
    select case
        when nullif(trim(coalesce(p_phase, '')), '') is null then _pkg_phase(p_year)
        when lower(trim(p_phase)) in ('preparatory', 'basic', 'specialized') then lower(trim(p_phase))
        else 'invalid_phase' end;
$$;

revoke execute on function _pkg_phase_of(text, int) from public, anon, authenticated;

do $$
declare
    v_def text;
    v_new text;
begin
    select pg_get_functiondef('public.sm_create_regulation_package(jsonb, jsonb, jsonb, boolean)'::regprocedure)
    into v_def;

    -- المجموعات
    v_new := replace(v_def,
        '_jtext(v_row, ''title''), _pkg_phase(_jint(v_row, ''year'')), _jint(v_row, ''credits'')) s;',
        '_jtext(v_row, ''title''), _pkg_phase_of(_jtext(v_row, ''phase''), _jint(v_row, ''year'')), _jint(v_row, ''credits'')) s;');
    if v_new = v_def then raise exception 'group phase marker not found'; end if;
    v_def := v_new;

    -- المواد
    v_new := replace(v_def,
        'v_result := sm_set_plan_course(v_prog, v_course, _pkg_phase(v_year),',
        'v_result := sm_set_plan_course(v_prog, v_course, _pkg_phase_of(_jtext(v_row, ''phase''), v_year),');
    if v_new = v_def then raise exception 'course phase marker not found'; end if;
    v_def := v_new;

    -- قيمة مرحلة غلط: نرفض الصف بكود واضح قبل ما يوصل لأي حفظ
    v_new := replace(v_def,
        'if lower(coalesce(_jtext(v_row, ''type''), ''course'')) <> ''group'' then continue; end if;
                v_code := upper(coalesce(_jtext(v_row, ''code''), ''''));',
        'if lower(coalesce(_jtext(v_row, ''type''), ''course'')) <> ''group'' then continue; end if;
                v_code := upper(coalesce(_jtext(v_row, ''code''), ''''));
                if _pkg_phase_of(_jtext(v_row, ''phase''), _jint(v_row, ''year'')) = ''invalid_phase'' then
                    v_out := v_out || _pkg_row(v_n, v_code, _jtext(v_row, ''title''), ''invalid_phase'');
                    continue;
                end if;');
    if v_new = v_def then raise exception 'group check marker not found'; end if;
    v_def := v_new;

    v_new := replace(v_def,
        'v_result  := ''ok'';

                select * into v_exist from courses where code = v_code;',
        'v_result  := ''ok'';

                if _pkg_phase_of(_jtext(v_row, ''phase''), v_year) = ''invalid_phase'' then
                    v_out := v_out || _pkg_row(v_n, v_code, v_title, ''invalid_phase'');
                    continue;
                end if;

                select * into v_exist from courses where code = v_code;');
    if v_new = v_def then raise exception 'course check marker not found'; end if;

    execute v_new;
end;
$$;

-- مجموع ساعات الخطة: التدريب الصيفي والمواد صفر الساعات مش جزء من ساعات التخرج
-- (لائحة 2007: 171 ساعة + 4 تدريبات صيفية منفصلة)، فمبتدخلش في مقارنة credits_mismatch.
do $$
declare
    v_def text;
    v_new text;
begin
    select pg_get_functiondef('public.sm_create_regulation_package(jsonb, jsonb, jsonb, boolean)'::regprocedure)
    into v_def;
    v_new := replace(v_def,
        'where pc.program_id = v_prog and pc.requirement = ''compulsory'';',
        'where pc.program_id = v_prog and pc.requirement = ''compulsory''
              and c.kind not in (''training'', ''zero_credit'');');
    if v_new = v_def then raise exception 'plan credits marker not found'; end if;
    execute v_new;
end;
$$;

revoke execute on function sm_create_regulation_package(jsonb, jsonb, jsonb, boolean) from public, anon;
grant execute on function sm_create_regulation_package(jsonb, jsonb, jsonb, boolean) to authenticated;
