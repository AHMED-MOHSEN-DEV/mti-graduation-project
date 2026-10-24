-- =====================================================================
-- 28_admin_regulations_and_academic_rules.sql — الأدمن بيدير اللوائح بالكامل + قواعد أكاديمية لكل لائحة
--
-- 1) دوال الكتالوج (لوائح، برامج، مواد، مجموعات اختيارية، خطط، نشر، معالج اللائحة) بقت متاحة للأدمن
--    كمان (is_admin() = أدمن أو مسئول نظام). الحسابات ونقل البيانات لسه لمسئول النظام بس.
-- 2) قاعدتين كانوا ثابتين في الكود بقوا جزء من اللائحة:
--    - warning_gpa_threshold: حد الإنذار الأكاديمي (المعدل الفصلي الأقل منه = إنذار). الافتراضي 2.0.
--    - level_thresholds: نسب الساعات المجتازة للمستويات الخمسة (الافتراضي 20/40/60/80%).
--    sm_save_regulation بتاخدهم كـ parameters اختيارية؛ لو اتبعتوا null بيفضلوا زي ما هما.
-- =====================================================================

-- 1) الأدمن بيعدّل الكتالوج
do $$
declare
    v_sig text;
    v_def text;
    v_new text;
begin
    foreach v_sig in array array[
        'public.sm_delete_regulation(integer)',
        'public.sm_set_regulation_published(integer, boolean)',
        'public.sm_create_regulation_package(jsonb, jsonb, jsonb, boolean)',
        'public.sm_save_program(integer, integer, text, text, text, integer, integer, integer)',
        'public.sm_delete_program(integer)',
        'public.sm_duplicate_program(integer, integer, text, text, text)',
        'public.sm_save_course(integer, text, text, integer, integer, integer, integer, text, boolean)',
        'public.sm_delete_course(integer)',
        'public.sm_save_elective_group(integer, integer, text, text, text, integer)',
        'public.sm_delete_elective_group(integer)',
        'public.sm_set_plan_course(integer, integer, text, text, integer, integer, integer)',
        'public.sm_remove_plan_course(integer, integer)'
    ] loop
        v_def := pg_get_functiondef(v_sig::regprocedure);
        v_new := replace(v_def, 'not is_system_manager()', 'not is_admin()');
        if v_new = v_def then raise exception '% has no is_system_manager() check', v_sig; end if;
        execute v_new;
    end loop;
end $$;

-- 2) قواعد أكاديمية لكل لائحة
alter table regulations
    add column warning_gpa_threshold numeric(3,2) not null default 2.00
        check (warning_gpa_threshold between 0 and 4),
    add column level_thresholds int[] not null default '{20,40,60,80}'
        check (array_length(level_thresholds, 1) = 4
               and level_thresholds[1] > 0 and level_thresholds[4] < 100
               and level_thresholds[1] < level_thresholds[2]
               and level_thresholds[2] < level_thresholds[3]
               and level_thresholds[3] < level_thresholds[4]);

drop function sm_save_regulation(int, text, text, text, int, int, int, numeric, int, int, numeric, int);

create function sm_save_regulation(
    p_id int, p_code text, p_name_ar text, p_name_en text, p_year int,
    p_max_default int, p_max_high int, p_threshold numeric, p_max_summer int,
    p_max_low int default null, p_low_threshold numeric default 2.0, p_max_summer_low int default null,
    p_warning_threshold numeric default null, p_level_thresholds int[] default null)
returns table(result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(trim(coalesce(p_code, '')));
    v_low_th numeric := coalesce(p_low_threshold, 2.0);
    v_warn   numeric;
    v_levels int[];
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    -- null = سيبه زي ما هو (أو الافتراضي للائحة الجديدة)
    select coalesce(p_warning_threshold, r.warning_gpa_threshold),
           coalesce(p_level_thresholds, r.level_thresholds)
      into v_warn, v_levels
      from regulations r where r.id = p_id;
    v_warn   := coalesce(v_warn, p_warning_threshold, 2.0);
    v_levels := coalesce(v_levels, p_level_thresholds, '{20,40,60,80}');

    if not is_admin() then v_result := 'not_allowed';
    elsif v_code !~ '^[A-Z0-9_-]{2,20}$' then v_result := 'invalid_code';
    elsif trim(coalesce(p_name_ar, '')) = '' then v_result := 'invalid_name';
    elsif p_max_default is null or p_max_high is null or p_max_summer is null or p_threshold is null
          or p_max_default < 1 or p_max_high < p_max_default or p_max_summer < 1
          or p_threshold < 0 or p_threshold > 4
          or v_low_th < 0 or v_low_th > 4
          or (p_max_low is not null and (p_max_low < 1 or p_max_low > p_max_default))
          or (p_max_summer_low is not null and (p_max_summer_low < 1 or p_max_summer_low > p_max_summer))
          or v_warn < 0 or v_warn > 4
          or coalesce(array_length(v_levels, 1), 0) <> 4
          or v_levels[1] <= 0 or v_levels[4] >= 100
          or not (v_levels[1] < v_levels[2] and v_levels[2] < v_levels[3] and v_levels[3] < v_levels[4])
          then v_result := 'invalid_value';
    elsif exists (select 1 from regulations where code = v_code and id is distinct from p_id) then
        v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from regulations where id = p_id) then
        v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into regulations (code, name_ar, name_en, effective_year, max_credits_default,
                                     max_credits_high, high_gpa_threshold, max_credits_summer,
                                     max_credits_low, low_gpa_threshold, max_credits_summer_low,
                                     warning_gpa_threshold, level_thresholds, is_published)
            values (v_code, trim(p_name_ar), nullif(trim(coalesce(p_name_en, '')), ''), p_year,
                    p_max_default, p_max_high, p_threshold, p_max_summer,
                    p_max_low, v_low_th, p_max_summer_low, v_warn, v_levels, false)
            returning id into v_id;
        else
            update regulations set code = v_code, name_ar = trim(p_name_ar),
                   name_en = nullif(trim(coalesce(p_name_en, '')), ''), effective_year = p_year,
                   max_credits_default = p_max_default, max_credits_high = p_max_high,
                   high_gpa_threshold = p_threshold, max_credits_summer = p_max_summer,
                   max_credits_low = p_max_low, low_gpa_threshold = v_low_th,
                   max_credits_summer_low = p_max_summer_low,
                   warning_gpa_threshold = v_warn, level_thresholds = v_levels
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;

revoke execute on function
    sm_save_regulation(int, text, text, text, int, int, int, numeric, int, int, numeric, int, numeric, int[])
from public, anon;

-- المستوى الدراسي بنسب لائحة الطالب (مادة 6)
create or replace function student_level(p_student uuid)
returns text language sql stable security definer set search_path = public as $$
    select case
        when pct <= t[1] then 'Freshman'
        when pct <= t[2] then 'Sophomore'
        when pct <= t[3] then 'Junior'
        when pct <= t[4] then 'Senior 1'
        else 'Senior 2' end
    from (
        select earned_credits(s.id) * 100.0 / p.total_credits as pct, r.level_thresholds as t
        from students s
        join programs p    on p.id = s.program_id
        join regulations r on r.id = p.regulation_id
        where s.id = p_student
    ) x;
$$;

-- الإنذار الأكاديمي بحد لائحة كل طالب (مادة 20)
do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.record_semester_warnings(integer)'::regprocedure);
    v_new := replace(v_def, 'where x.gpa < 2.0',
        'where x.gpa < (select r.warning_gpa_threshold from students s join programs p on p.id = s.program_id'
        || ' join regulations r on r.id = p.regulation_id where s.id = x.student_id)');
    if v_new = v_def then raise exception 'record_semester_warnings: threshold not found'; end if;
    execute v_new;
end $$;

-- النقل: القواعد الجديدة بتتصدّر وبتتستورد، والصف القديم من غيرها بيسيبها زي ما هي
create or replace function _imp_regulation(r jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(coalesce(_jtext(r, 'code'), ''));
    v_id     int;
    v_res    record;
    v_levels int[];
begin
    select id into v_id from regulations where code = v_code;
    if jsonb_typeof(r->'level_thresholds') = 'array' then
        select array_agg(x::int) into v_levels from jsonb_array_elements_text(r->'level_thresholds') x;
    end if;
    select * into v_res from sm_save_regulation(v_id, v_code, _jtext(r, 'name_ar'), _jtext(r, 'name_en'),
        _jint(r, 'effective_year'), coalesce(_jint(r, 'max_credits_default'), 18),
        coalesce(_jint(r, 'max_credits_high'), 21), coalesce(_jnum(r, 'high_gpa_threshold'), 3.0),
        coalesce(_jint(r, 'max_credits_summer'), 9),
        _jint(r, 'max_credits_low'), coalesce(_jnum(r, 'low_gpa_threshold'), 2.0),
        _jint(r, 'max_credits_summer_low'),
        _jnum(r, 'warning_gpa_threshold'), v_levels);
    return jsonb_build_object('result', v_res.result, 'key', v_code, 'label', _jtext(r, 'name_ar'));
end;
$$;

do $$
declare
    v_def text;
    v_new text;
begin
    v_def := pg_get_functiondef('public.sm_export_data(text[])'::regprocedure);
    v_new := replace(v_def, '''max_credits_summer_low'', g.max_credits_summer_low)',
        '''max_credits_summer_low'', g.max_credits_summer_low,' || E'\n' ||
        '                    ''warning_gpa_threshold'', g.warning_gpa_threshold, ''level_thresholds'', g.level_thresholds)');
    if v_new = v_def then raise exception 'sm_export_data: marker not found'; end if;
    execute v_new;
end $$;
