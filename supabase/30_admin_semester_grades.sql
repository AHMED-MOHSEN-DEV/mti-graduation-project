-- =====================================================================
-- 30_admin_semester_grades.sql — رصد درجات فصل كامل لطالب في خطوة واحدة (إدخال السجل يدويًا)
--
-- admin_set_semester_grades(p_student, p_semester, p_grades)
--   p_grades: [{course_id, grade}]. كل صف بيعدي على admin_set_grade بنفس قواعدها
--   (الخطة، جدول التقديرات، قواعد لائحة الطالب). لو أي صف اترفض مفيش ولا درجة بتتسجل.
--   بترجع JSON: {result: ok | failed | not_allowed | invalid_value, saved, failed: [{course_id, result}]}
-- =====================================================================

create function admin_set_semester_grades(p_student uuid, p_semester int, p_grades jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
    r        jsonb;
    v_res    text;
    v_saved  int   := 0;
    v_failed jsonb := '[]';
begin
    if not is_admin() then return jsonb_build_object('result', 'not_allowed'); end if;
    if p_grades is null or jsonb_typeof(p_grades) <> 'array' or jsonb_array_length(p_grades) = 0 then
        return jsonb_build_object('result', 'invalid_value');
    end if;

    begin
        for r in select value from jsonb_array_elements(p_grades) loop
            v_res := admin_set_grade(p_student, (r->>'course_id')::int, p_semester, r->>'grade');
            if v_res = 'ok' then
                v_saved := v_saved + 1;
            else
                v_failed := v_failed || jsonb_build_object('course_id', (r->>'course_id')::int, 'result', v_res);
            end if;
        end loop;
        if jsonb_array_length(v_failed) > 0 then
            raise exception 'semester_grades_failed';
        end if;
    exception when raise_exception then
        if sqlerrm <> 'semester_grades_failed' then raise; end if;
        return jsonb_build_object('result', 'failed', 'saved', 0, 'failed', v_failed);
    end;

    return jsonb_build_object('result', 'ok', 'saved', v_saved, 'failed', '[]'::jsonb);
end;
$$;

revoke execute on function admin_set_semester_grades(uuid, int, jsonb) from public, anon;
grant execute on function admin_set_semester_grades(uuid, int, jsonb) to authenticated;
