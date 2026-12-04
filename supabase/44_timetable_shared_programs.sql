-- 44: عمود program في جدول الكلية يقبل أكتر من برنامج (زي "COMM22, CONTROL22, BIO22").
-- جداول Phase A و B في قسم الكهرباء مشتركة بين الاتصالات والتحكم والبايو، فالمادة بتتدور بالاسم في خطط
-- البرامج دي كلها مع بعض. البرنامج المجهول في اللستة بيتجاهل لو فيه برنامج واحد على الأقل معروف،
-- ولو كلهم مجهولين = program_not_found (أو skipped مع p_skip_unknown) زي الأول.

do $$
declare
    v_def text := pg_get_functiondef('admin_import_timetable(int, jsonb, boolean, boolean)'::regprocedure);
    v_new text;
begin
    v_new := replace(v_def, 'v_prog     int;', 'v_prog     int;' || chr(10) || '    v_progs    int[];');
    v_new := replace(v_new, 'v_cid := null; v_prog := null;', 'v_cid := null; v_prog := null; v_progs := null;');
    v_new := replace(v_new,
        'select id into v_prog from programs where lower(code) = lower(v_t);' || chr(10)
        || '            if v_prog is null then',
        'select array_agg(id) into v_progs from programs' || chr(10)
        || '             where lower(code) in (select lower(x) from regexp_split_to_table(v_t, ''[\s,;/|+]+'') x where x <> '''');' || chr(10)
        || '            if v_progs is null then');
    v_new := replace(v_new, '(v_prog is null or exists', '(v_progs is null or exists');
    v_new := replace(v_new, 'pc.program_id = v_prog and', 'pc.program_id = any(v_progs) and');
    if v_new = v_def or position('v_prog is null' in v_new) > 0 or position('= v_prog ' in v_new) > 0
       or position('array_agg(id) into v_progs' in v_new) = 0 then
        raise exception 'admin_import_timetable: markers not found';
    end if;
    execute v_new;
end $$;
