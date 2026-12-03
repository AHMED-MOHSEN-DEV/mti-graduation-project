-- 38) مسئول النظام بيحدد لستة طلاب بعينهم لدكتور في الإشراف الأكاديمي (بالأكواد)، أو بيشيل مرشدهم.
--
-- sm_assign_advisees(p_advisor, p_codes, p_dry_run)
--   p_advisor = null → الطلاب دول بيبقوا من غير مرشد.
--   كله أو ولا حاجة: لو فيه كود مش موجود أو مش طالب، أو العدد هيعدّي حد الدكتور، مفيش حاجة بتتغير.
--   بترجع JSON:
--     {result, dry_run, assigned, moved, already, unknown:[codes], not_students:[codes], load, capacity}
--     result: ok / not_allowed / empty / not_an_advisor / unknown_codes / advisor_full
--     assigned = اللي هيتعينوا جداد عنده، moved = منهم كانوا مع دكتور تاني، already = معاه بالفعل
--     load / capacity = عدد طلابه بعد التعيين والحد بتاعه

create or replace function sm_assign_advisees(p_advisor uuid, p_codes text[], p_dry_run boolean default false)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
    v_codes    text[];
    v_unknown  text[];
    v_not_stu  text[];
    v_ids      uuid[];
    v_assigned int;
    v_moved    int;
    v_already  int;
    v_cap      int;
    v_load     int;
    v_counted  int;
begin
    if not is_system_manager() then return jsonb_build_object('result', 'not_allowed'); end if;

    -- الأكواد من غير مسافات ولا تكرار
    select coalesce(array_agg(distinct btrim(c)), '{}') into v_codes
    from unnest(coalesce(p_codes, '{}')) c where btrim(c) <> '';
    if cardinality(v_codes) = 0 then return jsonb_build_object('result', 'empty'); end if;
    if cardinality(v_codes) > 2000 then return jsonb_build_object('result', 'too_many'); end if;

    if p_advisor is not null and not exists (
        select 1 from profiles where id = p_advisor and role = 'advisor') then
        return jsonb_build_object('result', 'not_an_advisor');
    end if;

    select coalesce(array_agg(c order by c), '{}') into v_unknown
    from unnest(v_codes) c where not exists (select 1 from profiles p where p.university_code = c);
    select coalesce(array_agg(p.university_code order by p.university_code), '{}') into v_not_stu
    from profiles p where p.university_code = any(v_codes) and p.role <> 'student';

    if cardinality(v_unknown) > 0 or cardinality(v_not_stu) > 0 then
        return jsonb_build_object('result', 'unknown_codes', 'dry_run', p_dry_run,
            'unknown', to_jsonb(v_unknown), 'not_students', to_jsonb(v_not_stu));
    end if;

    select array_agg(s.id) into v_ids
    from students s join profiles p on p.id = s.id where p.university_code = any(v_codes);

    select count(*) filter (where s.advisor_id is distinct from p_advisor),
           count(*) filter (where s.advisor_id is distinct from p_advisor and s.advisor_id is not null),
           count(*) filter (where s.advisor_id is not distinct from p_advisor)
      into v_assigned, v_moved, v_already
    from students s where s.id = any(v_ids);

    if p_advisor is not null then
        select advisor_capacity into v_cap from profiles where id = p_advisor;
        -- الطلاب اللي بيتحسبوا في الحد (active / postponed) الجداد عليه
        select count(*) into v_counted from students s
        where s.id = any(v_ids) and s.advisor_id is distinct from p_advisor
          and s.status in ('active', 'postponed');
        v_load := _advisor_load(p_advisor) + v_counted;
        if v_cap is not null and v_load > v_cap then
            return jsonb_build_object('result', 'advisor_full', 'dry_run', p_dry_run,
                'assigned', v_assigned, 'load', v_load, 'capacity', v_cap);
        end if;
    end if;

    if not p_dry_run then
        update students set advisor_id = p_advisor
        where id = any(v_ids) and advisor_id is distinct from p_advisor;
    end if;

    return jsonb_build_object('result', 'ok', 'dry_run', p_dry_run,
        'assigned', v_assigned, 'moved', v_moved, 'already', v_already,
        'unknown', '[]'::jsonb, 'not_students', '[]'::jsonb,
        'load', v_load, 'capacity', v_cap);
end;
$$;

revoke execute on function sm_assign_advisees(uuid, text[], boolean) from public, anon;
grant execute on function sm_assign_advisees(uuid, text[], boolean) to authenticated;
