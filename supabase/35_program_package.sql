-- 35: برنامج جديد بخطته تحت لائحة موجودة
-- اللائحة ممكن تضم أكتر من برنامج، وورقة الخطة بتبقى لبرنامج واحد. الدالة دي زي
-- sm_create_regulation_package بالظبط بس من غير إنشاء لائحة: بتاخد id لائحة موجودة،
-- وتعمل البرنامج + مجموعاته + مكان كل مادة + المتطلبات في transaction واحدة (فحص ثم تطبيق).
-- مفيش فحص course_count هنا، لأن عدد مواد اللائحة بيخص برنامجها الأول (كل برنامج له خطته).

create or replace function public.sm_add_program_package(
    p_regulation int, p_program jsonb, p_rows jsonb, p_dry_run boolean default false)
returns jsonb
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
    v_out     jsonb := '[]'::jsonb;
    v_applied boolean := true;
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
    v_courses int;
begin
    if not is_admin() then return jsonb_build_object('result', 'not_allowed'); end if;
    if p_regulation is null or not exists (select 1 from regulations where id = p_regulation) then
        return jsonb_build_object('result', 'not_found');
    end if;
    if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) = 0 then
        return jsonb_build_object('result', 'empty');
    end if;
    if jsonb_array_length(p_rows) > 2000 then return jsonb_build_object('result', 'too_many'); end if;

    begin
        select * into v_res from sm_save_program(null, p_regulation,
            upper(coalesce(_jtext(p_program, 'code'), '')), _jtext(p_program, 'name_ar'),
            _jtext(p_program, 'name_en'), _jint(p_program, 'total_credits'),
            coalesce(_jint(p_program, 'max_main_terms'), 20), _jint(p_program, 'min_credits_per_term'));
        v_prog := v_res.saved_id;
        v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_program, 'code'), '')),
                                   _jtext(p_program, 'name_ar'), v_res.result);

        if v_prog is not null then
            v_n := 0;
            for v_row in select * from jsonb_array_elements(p_rows) loop
                v_n := v_n + 1;
                if lower(coalesce(_jtext(v_row, 'type'), 'course')) <> 'group' then continue; end if;
                v_code := upper(coalesce(_jtext(v_row, 'code'), ''));
                if _pkg_phase_of(_jtext(v_row, 'phase'), _jint(v_row, 'year')) = 'invalid_phase' then
                    v_out := v_out || _pkg_row(v_n, v_code, _jtext(v_row, 'title'), 'invalid_phase');
                    continue;
                end if;
                select s.result into v_result from sm_save_elective_group(null, v_prog, v_code,
                    _jtext(v_row, 'title'), _pkg_phase_of(_jtext(v_row, 'phase'), _jint(v_row, 'year')), _jint(v_row, 'credits')) s;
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

                if _pkg_phase_of(_jtext(v_row, 'phase'), v_year) = 'invalid_phase' then
                    v_out := v_out || _pkg_row(v_n, v_code, v_title, 'invalid_phase');
                    continue;
                end if;

                -- المادة المشتركة بين البرامج (أو اللوائح) بنفس الكود بتتعاد استخدامها لو اسمها وساعاتها زي ما هي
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
                    v_result := sm_set_plan_course(v_prog, v_course, _pkg_phase_of(_jtext(v_row, 'phase'), v_year),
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
            where pc.program_id = v_prog and pc.requirement = 'compulsory'
              and c.kind not in ('training', 'zero_credit');
            v_plan := v_plan + coalesce((select sum(min_credits) from elective_groups where program_id = v_prog), 0);
            select total_credits into v_total from programs where id = v_prog;
            if v_plan <> v_total then
                v_out := v_out || _pkg_row(0, upper(coalesce(_jtext(p_program, 'code'), '')),
                                           v_plan || ' / ' || v_total, 'credits_mismatch');
            end if;

            select count(*) into v_courses from program_courses where program_id = v_prog;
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
                              'plan_courses', v_courses, 'rows', v_out);
end;
$function$;

revoke execute on function public.sm_add_program_package(int, jsonb, jsonb, boolean) from public, anon;
grant execute on function public.sm_add_program_package(int, jsonb, jsonb, boolean) to authenticated;
