-- 32) نظام الدراسة في اللائحة وعدد موادها
--
-- 1) regulations.study_system: نظام الدراسة (credit_hours = ساعات معتمدة، semesters = فصلي، annual = سنوي).
--    اللوائح الموجودة كلها ساعات معتمدة.
-- 2) regulations.course_count: عدد مواد خطة اللائحة (المواد نفسها، من غير المجموعات الاختيارية). اختياري.
-- 3) sm_set_regulation_profile(p_id, p_system, p_course_count): تعديلهم من شاشة اللوائح.
-- 4) sm_create_regulation_package بياخد study_system و course_count في p_regulation، ولو عدد مواد الورقة
--    مختلف عن العدد اللي اتكتب بيرجع صف course_count_mismatch ("الموجود / المطلوب") وولا حاجة بتتضاف.
--    و invalid_system لو النظام مش معروف. والنتيجة فيها plan_courses و course_count.

alter table regulations
    add column if not exists study_system text not null default 'credit_hours',
    add column if not exists course_count int;

alter table regulations drop constraint if exists regulations_study_system_check;
alter table regulations add constraint regulations_study_system_check
    check (study_system in ('credit_hours', 'semesters', 'annual'));
alter table regulations drop constraint if exists regulations_course_count_check;
alter table regulations add constraint regulations_course_count_check
    check (course_count is null or course_count between 1 and 500);

create or replace function sm_set_regulation_profile(p_id int, p_system text, p_course_count int)
returns text
language plpgsql
security definer
set search_path = public
as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if p_system is null or p_system not in ('credit_hours', 'semesters', 'annual') then
        return 'invalid_system';
    end if;
    if p_course_count is not null and (p_course_count < 1 or p_course_count > 500) then
        return 'invalid_course_count';
    end if;
    update regulations set study_system = p_system, course_count = p_course_count where id = p_id;
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;

revoke execute on function sm_set_regulation_profile(int, text, int) from public, anon;
grant execute on function sm_set_regulation_profile(int, text, int) to authenticated;

create or replace function sm_create_regulation_package(p_regulation jsonb, p_program jsonb, p_rows jsonb, p_dry_run boolean default false)
returns jsonb
language plpgsql
security definer
set search_path = public
as $function$
declare
    v_out     jsonb := '[]'::jsonb;
    v_applied boolean := true;
    v_reg     int;
    v_prog    int;
    v_n       int;
    v_row     jsonb;
    v_res     record;
    v_result  text;
    v_code    text;
    v_title   text;
    v_credits int;
    v_year    int;
    v_term    int;
    v_course  int;
    v_group   int;
    v_gcode   text;
    v_exist   courses%rowtype;
    v_cell    text;
    v_item    text;
    v_parts   text[];
    v_pre_id  int;
    v_total   int;
    v_plan    int;
    v_failed  int;
    v_system  text := lower(coalesce(_jtext(p_regulation, 'study_system'), 'credit_hours'));
    v_count   int := _jint(p_regulation, 'course_count');
    v_courses int;
begin
    if not is_admin() then return jsonb_build_object('result', 'not_allowed'); end if;
    if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) = 0 then
        return jsonb_build_object('result', 'empty');
    end if;
    if jsonb_array_length(p_rows) > 2000 then return jsonb_build_object('result', 'too_many'); end if;
    if v_system not in ('credit_hours', 'semesters', 'annual') then
        return jsonb_build_object('result', 'invalid_system');
    end if;
    if v_count is not null and (v_count < 1 or v_count > 500) then
        return jsonb_build_object('result', 'invalid_course_count');
    end if;

    begin
        select * into v_res from sm_save_regulation(null,
            upper(coalesce(_jtext(p_regulation, 'code'), '')), _jtext(p_regulation, 'name_ar'),
            _jtext(p_regulation, 'name_en'), _jint(p_regulation, 'effective_year'),
            coalesce(_jint(p_regulation, 'max_credits_default'), 18),
            coalesce(_jint(p_regulation, 'max_credits_high'), 21),
            coalesce(_jnum(p_regulation, 'high_gpa_threshold'), 3.0),
            coalesce(_jint(p_regulation, 'max_credits_summer'), 9),
            _jint(p_regulation, 'max_credits_low'), coalesce(_jnum(p_regulation, 'low_gpa_threshold'), 2.0),
            _jint(p_regulation, 'max_credits_summer_low'));
        v_reg := v_res.saved_id;
        v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_regulation, 'code'), '')),
                                   _jtext(p_regulation, 'name_ar'), v_res.result);

        if v_reg is not null then
            update regulations set study_system = v_system, course_count = v_count where id = v_reg;

            select * into v_res from sm_save_program(null, v_reg,
                upper(coalesce(_jtext(p_program, 'code'), '')), _jtext(p_program, 'name_ar'),
                _jtext(p_program, 'name_en'), _jint(p_program, 'total_credits'),
                coalesce(_jint(p_program, 'max_main_terms'), 20), _jint(p_program, 'min_credits_per_term'));
            v_prog := v_res.saved_id;
            v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_program, 'code'), '')),
                                       _jtext(p_program, 'name_ar'), v_res.result);
        end if;

        if v_prog is not null then
            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) <> 'group' then continue; end if;
                v_code := upper(coalesce(_jtext(v_row, 'code'), ''));
                select s.result into v_result from sm_save_elective_group(null, v_prog, v_code,
                    _jtext(v_row, 'title'), _pkg_phase(_jint(v_row, 'year')), _jint(v_row, 'credits')) s;
                v_out := v_out || _pkg_row(v_n, v_code, _jtext(v_row, 'title'), v_result);
            end loop;

            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) = 'group' then continue; end if;
                v_code    := _norm_course_code(v_row->>'code');
                v_title   := _jtext(v_row, 'title');
                v_credits := _jint(v_row, 'credits');
                v_year    := _jint(v_row, 'year');
                v_term    := _jint(v_row, 'term');
                v_gcode   := upper(_jtext(v_row, 'group'));
                v_course  := null;
                v_group   := null;
                v_result  := 'ok';

                select * into v_exist from courses where code = v_code;
                if found then
                    if v_exist.title is distinct from trim(coalesce(v_title, ''))
                       or v_exist.credits is distinct from v_credits then
                        v_result := 'course_differs';
                    else
                        v_course := v_exist.id;
                    end if;
                else
                    select * into v_res from sm_save_course(null, v_code, v_title, v_credits,
                        coalesce(_jint(v_row, 'lecture'), 0), coalesce(_jint(v_row, 'exercise'), 0),
                        coalesce(_jint(v_row, 'lab'), 0), lower(coalesce(_jtext(v_row, 'kind'), 'regular')), true);
                    v_result := v_res.result;
                    v_course := v_res.saved_id;
                    if v_result = 'ok' and _jint(v_row, 'min_earned_credits') is not null then
                        update courses set min_earned_credits = _jint(v_row, 'min_earned_credits')
                        where id = v_course;
                    end if;
                end if;

                if v_result = 'ok' and v_gcode is not null then
                    select id into v_group from elective_groups where program_id = v_prog and code = v_gcode;
                    if v_group is null then v_result := 'group_not_found'; end if;
                end if;

                if v_result = 'ok' then
                    v_result := sm_set_plan_course(v_prog, v_course, _pkg_phase(v_year),
                        case when v_group is null then 'compulsory' else 'elective' end,
                        v_group, v_year, v_term);
                end if;
                v_out := v_out || _pkg_row(v_n, v_code, v_title, v_result);
            end loop;

            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                v_cell := _jtext(v_row, 'prerequisites');
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) = 'group' or v_cell is null then continue; end if;
                v_code := _norm_course_code(v_row->>'code');
                select id into v_course from courses where code = v_code;
                if v_course is null then continue; end if;

                foreach v_item in array regexp_split_to_array(v_cell, '\s*;\s*') loop
                    if trim(v_item) = '' then continue; end if;
                    v_parts := regexp_split_to_array(v_item, '\s*:\s*');
                    select id into v_pre_id from courses where code = _norm_course_code(v_parts[1]);
                    if v_pre_id is null then
                        v_result := 'course_not_found';
                    else
                        v_result := admin_add_prerequisite(v_course, v_pre_id, upper(coalesce(v_parts[2], 'D')));
                        if v_result = 'already_exists' then v_result := 'ok'; end if;
                    end if;
                    if v_result <> 'ok' then
                        v_out := v_out || _pkg_row(v_n, v_code || ' ← ' || _norm_course_code(v_parts[1]),
                                                   _jtext(v_row, 'title'), v_result);
                    end if;
                end loop;
            end loop;

            select coalesce(sum(c.credits), 0) into v_plan
            from program_courses pc join courses c on c.id = pc.course_id
            where pc.program_id = v_prog and pc.requirement = 'compulsory';
            v_plan := v_plan + coalesce((select sum(min_credits) from elective_groups where program_id = v_prog), 0);
            select total_credits into v_total from programs where id = v_prog;
            if v_plan <> v_total then
                v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_program, 'code'), '')),
                                           v_plan || ' / ' || v_total, 'credits_mismatch');
            end if;

            -- عدد المواد اللي في الخطة لازم يساوي العدد المكتوب في اللائحة (لو اتكتب)
            select count(*) into v_courses from program_courses where program_id = v_prog;
            if v_count is not null and v_courses <> v_count then
                v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_regulation, 'code'), '')),
                                           v_courses || ' / ' || v_count, 'course_count_mismatch');
            end if;
        end if;

        select count(*) into v_failed from jsonb_array_elements(v_out) x where x->>'result' <> 'ok';
        if p_dry_run or v_failed > 0 then raise exception 'rollback_import'; end if;
    exception when raise_exception then
        if sqlerrm <> 'rollback_import' then raise; end if;
        v_applied := false;
    end;

    select count(*) into v_failed from jsonb_array_elements(v_out) x where x->>'result' <> 'ok';
    return jsonb_build_object('result', 'ok', 'applied', v_applied, 'dry_run', p_dry_run,
                              'total', jsonb_array_length(p_rows), 'failed', v_failed,
                              'plan_credits', v_plan, 'program_credits', v_total,
                              'plan_courses', v_courses, 'course_count', v_count, 'rows', v_out);
end;
$function$;

revoke execute on function sm_create_regulation_package(jsonb, jsonb, jsonb, boolean) from public, anon;
grant execute on function sm_create_regulation_package(jsonb, jsonb, jsonb, boolean) to authenticated;
