-- 49) تعديل المحاضرة المشتركة مرة واحدة لكل مجموعاتها
-- الدكتور بيدي محاضرة واحدة بتحضرها كذا مجموعة (1-D و2-D و3-D)، وهي في الجدول ميعاد متكرر في شعبة كل مجموعة.
-- admin_edit_meeting بقى ياخد p_shared: شعب المجموعات التانية اللي فيها نفس المحاضرة (نفس المادة واليوم والبداية)،
-- والتعديل بيتطبق على كلهم مع بعض (كله أو ولا حاجة). الفحص بيتجاهل نسخ المحاضرة نفسها في المجموعات التانية،
-- فتحريكها مش بيعمل تعارض قاعة أو مدرس مع نفسها. تغيير المادة بيحرّك ميعاد كل مجموعة لشعبة المادة الجديدة في مجموعتها.
-- الأكواد زي ما هي، وزيادة: not_found لو شعبة من p_shared مش فيها الميعاد ده أو مادتها أو فصلها مختلف.

drop function if exists public.admin_edit_meeting(integer, integer, time, integer, jsonb, boolean);

create or replace function public.admin_edit_meeting(
    p_section integer, p_day integer, p_start time, p_course integer, p_meeting jsonb,
    p_force boolean default false, p_shared integer[] default null)
returns jsonb
language plpgsql
security definer
set search_path to 'public'
as $function$
declare
    v_src     sections%rowtype;
    v_one     sections%rowtype;
    v_srcs    int[] := '{}';
    v_groups  text[] := '{}';
    v_mids    int[] := '{}';
    v_targets int[] := '{}';
    v_instrs  uuid[] := '{}';
    v_mid     int;
    v_course  int;
    v_target  int;
    v_instr   uuid;
    v_first   int;
    v_day     int;
    v_start   time;
    v_end     time;
    v_kind    text;
    v_room    text;
    v_staff   text;
    v_codes   jsonb;
    v_n       int;
    v_i       int;
    v_known   int[];
    v_warn    jsonb := '[]'::jsonb;
    v_id      int;
begin
    if not is_operator() then return jsonb_build_object('result', 'not_allowed', 'applied', false); end if;

    select * into v_src from sections where id = p_section;
    if v_src.id is null then
        return jsonb_build_object('result', 'not_found', 'applied', false);
    end if;

    -- الشعبة نفسها أول، وبعدها شعب المجموعات التانية في نفس المحاضرة
    foreach v_id in array array_prepend(p_section, coalesce(p_shared, '{}')) loop
        if v_id = any(v_srcs) then continue; end if;
        select * into v_one from sections where id = v_id;
        if v_one.id is null or v_one.course_id <> v_src.course_id or v_one.semester_id <> v_src.semester_id then
            return jsonb_build_object('result', 'not_found', 'applied', false);
        end if;
        if v_one.linked_to is not null then
            return jsonb_build_object('result', 'linked_section', 'applied', false);
        end if;
        select id into v_mid from section_meetings
         where section_id = v_id and day_of_week = p_day and start_time = p_start
         order by id limit 1;
        if v_mid is null then
            return jsonb_build_object('result', 'not_found', 'applied', false);
        end if;
        v_srcs := v_srcs || v_id;
        v_mids := v_mids || v_mid;
        v_groups := v_groups || lower(v_one.group_name);
    end loop;

    v_course := coalesce(p_course, v_src.course_id);
    if not exists (select 1 from courses where id = v_course) then
        return jsonb_build_object('result', 'course_not_found', 'applied', false);
    end if;

    begin
        v_day := (p_meeting->>'day')::int;
        v_start := (p_meeting->>'start')::time;
        v_end := (p_meeting->>'end')::time;
        v_kind := coalesce(nullif(p_meeting->>'kind', ''), 'lecture');
        v_room := nullif(trim(coalesce(p_meeting->>'room', '')), '');
        v_staff := nullif(trim(coalesce(p_meeting->>'staff', '')), '');
    exception when others then
        return jsonb_build_object('result', 'invalid_meeting', 'applied', false);
    end;
    if v_day is null or v_start is null or v_end is null or v_day not between 0 and 6 or v_end <= v_start
       or v_kind not in ('lecture', 'tutorial', 'lab') then
        return jsonb_build_object('result', 'invalid_meeting', 'applied', false);
    end if;

    -- الشعبة اللي الميعاد هيروحلها في كل مجموعة (null = هتتعمل)
    for v_i in 1 .. array_length(v_srcs, 1) loop
        select * into v_one from sections where id = v_srcs[v_i];
        v_target := null; v_instr := null;
        if v_course = v_one.course_id then
            v_target := v_one.id;
            v_instr := v_one.instructor_id;
        else
            select id, instructor_id into v_target, v_instr from sections
             where semester_id = v_one.semester_id and course_id = v_course and linked_to is null
               and group_name is not distinct from v_one.group_name
             order by section_no limit 1;
        end if;
        v_targets := v_targets || v_target;
        if v_instr is not null then v_instrs := v_instrs || v_instr; end if;
    end loop;
    v_known := array_remove(v_targets, null);

    if exists (
        select 1 from section_meetings x
         where x.section_id = any(v_known) and x.id <> all(v_mids) and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time) then
        return jsonb_build_object('result', 'meeting_overlap', 'applied', false);
    end if;

    if v_room is not null then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and x.id <> all(v_mids) and s.id <> all(v_known)
           and s.linked_to is null
           and lower(x.room) = lower(v_room) and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time
           and not _shared_slot(s.course_id, v_course, x.day_of_week, v_day, x.start_time, v_start, x.end_time, v_end);
        if v_codes is not null then
            return jsonb_build_object('result', 'room_conflict', 'applied', false, 'codes', v_codes);
        end if;
    end if;

    if cardinality(v_instrs) > 0 then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and s.instructor_id = any(v_instrs) and x.id <> all(v_mids)
           and s.id <> all(v_known) and s.linked_to is null and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time
           and not _shared_slot(s.course_id, v_course, x.day_of_week, v_day, x.start_time, v_start, x.end_time, v_end);
        if v_codes is not null then
            return jsonb_build_object('result', 'instructor_conflict', 'applied', false, 'codes', v_codes);
        end if;
    end if;

    if cardinality(array_remove(v_groups, null)) > 0 then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and lower(s.group_name) = any(v_groups)
           and s.linked_to is null
           and x.id <> all(v_mids) and s.course_id <> v_course and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time;
        if v_codes is not null then
            v_warn := v_warn || jsonb_build_object('kind', 'group_conflict', 'codes', v_codes);
        end if;
    end if;

    if v_staff is not null then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and x.id <> all(v_mids) and x.staff is not null
           and s.linked_to is null
           and x.day_of_week = v_day and x.start_time < v_end and v_start < x.end_time
           and not _shared_slot(s.course_id, v_course, x.day_of_week, v_day, x.start_time, v_start, x.end_time, v_end)
           and exists (
               select 1
                 from regexp_split_to_table(lower(x.staff), '\s*[/,،&]\s*') a
                 join regexp_split_to_table(lower(v_staff), '\s*[/,،&]\s*') b on trim(a) = trim(b)
                where trim(a) <> '');
        if v_codes is not null then
            v_warn := v_warn || jsonb_build_object('kind', 'staff_busy', 'codes', v_codes);
        end if;
    end if;

    if cardinality(v_known) > 0 then
        select count(distinct e.student_id), jsonb_agg(distinct c.code) into v_n, v_codes
          from enrollments e
          join enrollments o on o.student_id = e.student_id and o.id <> e.id and o.status in ('requested', 'enrolled')
          join sections os on os.id = o.section_id and os.id <> all(v_known)
                          and (os.linked_to is null or os.linked_to <> all(v_known))
          join courses c on c.id = os.course_id
          join section_meetings x on x.section_id = os.id
         where (e.section_id = any(v_known) or e.section_id in (select id from sections where linked_to = any(v_known)))
           and e.status in ('requested', 'enrolled')
           and x.id <> all(v_mids) and x.day_of_week = v_day and x.start_time < v_end and v_start < x.end_time;
        if v_n > 0 then
            v_warn := v_warn || jsonb_build_object('kind', 'students_clash', 'a', v_n, 'codes', v_codes);
        end if;
    end if;

    if v_course <> v_src.course_id then
        select count(*) into v_n from enrollments
         where section_id = any(v_srcs) and status in ('requested', 'enrolled');
        if v_n > 0 then
            v_warn := v_warn || jsonb_build_object('kind', 'source_has_students', 'a', v_n);
        end if;
    end if;

    if jsonb_array_length(v_warn) > 0 and not p_force then
        return jsonb_build_object('result', 'ok', 'applied', false, 'warnings', v_warn);
    end if;

    for v_i in 1 .. array_length(v_srcs, 1) loop
        select * into v_one from sections where id = v_srcs[v_i];
        v_target := v_targets[v_i];
        if v_target is null then
            insert into sections (course_id, semester_id, section_no, capacity, group_name)
            values (v_course, v_one.semester_id,
                    (select coalesce(max(section_no), 0) + 1 from sections
                      where course_id = v_course and semester_id = v_one.semester_id),
                    v_one.capacity, v_one.group_name)
            returning id into v_target;
        end if;
        if v_i = 1 then v_first := v_target; end if;

        update section_meetings
           set section_id = v_target, day_of_week = v_day, start_time = v_start, end_time = v_end,
               kind = v_kind::meeting_kind, room = v_room, staff = v_staff
         where id = v_mids[v_i];

        if v_target <> v_one.id
           and not exists (select 1 from section_meetings where section_id = v_one.id)
           and not exists (select 1 from enrollments where section_id = v_one.id)
           and not exists (select 1 from waitlist where section_id = v_one.id) then
            delete from sections where id = v_one.id;
        end if;
    end loop;

    return jsonb_build_object('result', 'ok', 'applied', true, 'warnings', v_warn, 'section_id', v_first,
                              'groups', array_length(v_srcs, 1));
end;
$function$;

revoke execute on function public.admin_edit_meeting(integer, integer, time, integer, jsonb, boolean, integer[]) from public, anon;
grant execute on function public.admin_edit_meeting(integer, integer, time, integer, jsonb, boolean, integer[]) to authenticated;
