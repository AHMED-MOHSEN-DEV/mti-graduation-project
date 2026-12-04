-- 45: تعديل ميعاد واحد من الجدول يدويًا (الأدمن بيدوس على الخانة في الجدول ويغيّر المادة أو اليوم أو الوقت أو القاعة أو المحاضر).
--
-- admin_edit_meeting(p_section, p_day, p_start, p_course, p_meeting, p_force)
--   * الميعاد بيتحدد بشعبته ويومه ووقت بدايته القديمين.
--   * p_course: المادة الجديدة (null = نفس المادة). لو اتغيرت، الميعاد بيتنقل لشعبة المادة الجديدة في نفس المجموعة
--     (ولو مفيش بتتعمل)، والشعبة القديمة لو فضيت من المواعيد ومفيهاش طلاب بتتشال.
--   * p_meeting: {day, start, end, kind, room, staff}.
--   * أخطاء بتمنع الحفظ: not_allowed / not_found / course_not_found / invalid_meeting / meeting_overlap (ميعاد تاني
--     لنفس الشعبة في نفس الوقت) / room_conflict / instructor_conflict، ومعاها `codes` (المواد اللي واخدة القاعة أو المدرس).
--   * تحذيرات (الحفظ بيحصل بس مع p_force): group_conflict (مادة تانية في نفس المجموعة في نفس الوقت) /
--     staff_busy (نفس المحاضر في ميعاد تاني) / students_clash (a = عدد الطلاب المسجلين اللي الوقت الجديد بيتعارض مع
--     مواد تانية عندهم) / source_has_students (a = طلاب الشعبة القديمة لما المادة بتتغير).
--   * بيرجّع JSON: {result, applied, warnings:[{kind, codes, a}], codes, section_id}.
--     من غير تحذيرات بيتحفظ على طول، ومع تحذيرات بيرجع applied = false لحد ما يتبعت p_force = true.

create or replace function admin_edit_meeting(
    p_section int, p_day int, p_start time,
    p_course int, p_meeting jsonb, p_force boolean default false)
returns jsonb
language plpgsql
security definer
set search_path to 'public'
as $$
declare
    v_src     sections%rowtype;
    v_mid     int;
    v_course  int;
    v_target  int;
    v_create  boolean := false;
    v_day     int;
    v_start   time;
    v_end     time;
    v_kind    text;
    v_room    text;
    v_staff   text;
    v_instr   uuid;
    v_codes   jsonb;
    v_n       int;
    v_warn    jsonb := '[]'::jsonb;
begin
    if not is_operator() then return jsonb_build_object('result', 'not_allowed', 'applied', false); end if;

    select * into v_src from sections where id = p_section;
    select id into v_mid from section_meetings
     where section_id = p_section and day_of_week = p_day and start_time = p_start
     order by id limit 1;
    if v_src.id is null or v_mid is null then
        return jsonb_build_object('result', 'not_found', 'applied', false);
    end if;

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

    -- الشعبة اللي الميعاد هيبقى فيها
    if v_course = v_src.course_id then
        v_target := v_src.id;
        v_instr := v_src.instructor_id;
    else
        select id, instructor_id into v_target, v_instr from sections
         where semester_id = v_src.semester_id and course_id = v_course
           and group_name is not distinct from v_src.group_name
         order by section_no limit 1;
        v_create := v_target is null;
    end if;

    -- ── أخطاء ──
    if v_target is not null and exists (
        select 1 from section_meetings x
         where x.section_id = v_target and x.id <> v_mid and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time) then
        return jsonb_build_object('result', 'meeting_overlap', 'applied', false);
    end if;

    if v_room is not null then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and x.id <> v_mid and s.id is distinct from v_target
           and lower(x.room) = lower(v_room) and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time
           and not _shared_slot(s.course_id, v_course, x.day_of_week, v_day, x.start_time, v_start, x.end_time, v_end);
        if v_codes is not null then
            return jsonb_build_object('result', 'room_conflict', 'applied', false, 'codes', v_codes);
        end if;
    end if;

    if v_instr is not null then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and s.instructor_id = v_instr and x.id <> v_mid
           and s.id is distinct from v_target and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time
           and not _shared_slot(s.course_id, v_course, x.day_of_week, v_day, x.start_time, v_start, x.end_time, v_end);
        if v_codes is not null then
            return jsonb_build_object('result', 'instructor_conflict', 'applied', false, 'codes', v_codes);
        end if;
    end if;

    -- ── تحذيرات ──
    if v_src.group_name is not null then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and lower(s.group_name) = lower(v_src.group_name)
           and x.id <> v_mid and s.course_id <> v_course and x.day_of_week = v_day
           and x.start_time < v_end and v_start < x.end_time;
        if v_codes is not null then
            v_warn := v_warn || jsonb_build_object('kind', 'group_conflict', 'codes', v_codes);
        end if;
    end if;

    if v_staff is not null then
        select jsonb_agg(distinct c.code) into v_codes
          from section_meetings x join sections s on s.id = x.section_id join courses c on c.id = s.course_id
         where s.semester_id = v_src.semester_id and x.id <> v_mid and x.staff is not null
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

    -- الطلاب اللي في الشعبة اللي الميعاد هيبقى فيها، وعندهم مادة تانية في الوقت الجديد
    if v_target is not null then
        select count(distinct e.student_id), jsonb_agg(distinct c.code) into v_n, v_codes
          from enrollments e
          join enrollments o on o.student_id = e.student_id and o.id <> e.id and o.status in ('requested', 'enrolled')
          join sections os on os.id = o.section_id and os.id <> v_target
          join courses c on c.id = os.course_id
          join section_meetings x on x.section_id = os.id
         where e.section_id = v_target and e.status in ('requested', 'enrolled')
           and x.id <> v_mid and x.day_of_week = v_day and x.start_time < v_end and v_start < x.end_time;
        if v_n > 0 then
            v_warn := v_warn || jsonb_build_object('kind', 'students_clash', 'a', v_n, 'codes', v_codes);
        end if;
    end if;

    if v_course <> v_src.course_id then
        select count(*) into v_n from enrollments
         where section_id = v_src.id and status in ('requested', 'enrolled');
        if v_n > 0 then
            v_warn := v_warn || jsonb_build_object('kind', 'source_has_students', 'a', v_n);
        end if;
    end if;

    if jsonb_array_length(v_warn) > 0 and not p_force then
        return jsonb_build_object('result', 'ok', 'applied', false, 'warnings', v_warn);
    end if;

    -- ── الحفظ ──
    if v_create then
        insert into sections (course_id, semester_id, section_no, capacity, group_name)
        values (v_course, v_src.semester_id,
                (select coalesce(max(section_no), 0) + 1 from sections
                  where course_id = v_course and semester_id = v_src.semester_id),
                v_src.capacity, v_src.group_name)
        returning id into v_target;
    end if;

    update section_meetings
       set section_id = v_target, day_of_week = v_day, start_time = v_start, end_time = v_end,
           kind = v_kind::meeting_kind, room = v_room, staff = v_staff
     where id = v_mid;

    -- الشعبة القديمة فضيت ومفيهاش حد = كانت للمادة الغلط
    if v_target <> v_src.id
       and not exists (select 1 from section_meetings where section_id = v_src.id)
       and not exists (select 1 from enrollments where section_id = v_src.id)
       and not exists (select 1 from waitlist where section_id = v_src.id) then
        delete from sections where id = v_src.id;
    end if;

    return jsonb_build_object('result', 'ok', 'applied', true, 'warnings', v_warn, 'section_id', v_target);
end;
$$;

revoke execute on function admin_edit_meeting(int, int, time, int, jsonb, boolean) from public, anon;
grant execute on function admin_edit_meeting(int, int, time, int, jsonb, boolean) to authenticated;
