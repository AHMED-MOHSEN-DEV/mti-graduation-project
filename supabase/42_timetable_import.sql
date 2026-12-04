-- 42: رفع جدول المحاضرات والسكاشن من Excel (الأدمن)، والطالب يشوف المادة اللي بيتعارض معاها.
--
-- * sections.group_name: المجموعة اللي الشعبة دي ليها في الجدول (زي "Electrical Phase 1-A"). كل مجموعة = شعبة للمادة.
-- * section_meetings.staff: أسماء اللي بيدّوا الميعاد ده (دكتور المحاضرة أو معيدين السكشن/المعمل) كنص.
-- * المحاضرة المشتركة: نفس المادة في نفس القاعة ونفس الميعاد لأكتر من مجموعة مش تعارض (قاعة ولا مدرس).
-- * admin_import_timetable: صف لكل ميعاد، فحص ثم تطبيق، كله أو ولا حاجة (زي باقي الاستيرادات).
-- * my_offered_sections: group_name و conflicts_with (أكواد المواد اللي في طلب الطالب ومتعارضة مع الشعبة).
-- * staff_sections: group_name. وكل مكان بيرجّع المواعيد بقى فيه 'staff'.

create extension if not exists pg_trgm with schema extensions;

alter table sections add column if not exists group_name text;
alter table section_meetings add column if not exists staff text;

-- ميعاد مشترك: نفس المادة ونفس اليوم والوقت بالظبط (محاضرة بتحضرها كذا مجموعة)
create or replace function _shared_slot(p_course_a int, p_course_b int, p_day_a int, p_day_b int,
                                        p_start_a time, p_start_b time, p_end_a time, p_end_b time)
returns boolean
language sql
immutable
as $$
    select p_course_a = p_course_b and p_day_a = p_day_b and p_start_a = p_start_b and p_end_a = p_end_b;
$$;
revoke execute on function _shared_slot(int, int, int, int, time, time, time, time) from public, anon, authenticated;

-- ── تعديل المواعيد يدويًا: المحاضرة المشتركة مسموحة، و'staff' اختياري ─────────────────────────
create or replace function admin_set_section_meetings(p_section integer, p_meetings jsonb)
returns text
language plpgsql
security definer
set search_path to 'public'
as $$
declare
    v_sec    sections%rowtype;
    m        jsonb;
    v_day    int;
    v_start  time;
    v_end    time;
    v_kind   text;
    v_room   text;
    v_staff  text;
begin
    if not is_operator() then return 'not_allowed'; end if;
    select * into v_sec from sections where id = p_section;
    if not found then return 'not_found'; end if;
    if jsonb_typeof(p_meetings) is distinct from 'array' then return 'invalid_meeting'; end if;

    delete from section_meetings where section_id = p_section;

    for m in select * from jsonb_array_elements(p_meetings) loop
        begin
            v_day := (m->>'day')::int;
            v_start := (m->>'start')::time;
            v_end := (m->>'end')::time;
            v_kind := coalesce(nullif(m->>'kind', ''), 'lecture');
            v_room := nullif(trim(coalesce(m->>'room', '')), '');
            v_staff := nullif(trim(coalesce(m->>'staff', '')), '');
            if v_day not between 0 and 6 or v_end <= v_start
               or v_kind not in ('lecture', 'tutorial', 'lab') then
                raise exception 'invalid_meeting';
            end if;
        exception when others then
            raise exception 'invalid_meeting';
        end;

        if exists (select 1 from section_meetings x where x.section_id = p_section and x.day_of_week = v_day
                   and x.start_time < v_end and v_start < x.end_time) then
            raise exception 'invalid_meeting';
        end if;
        if v_sec.instructor_id is not null and exists (
            select 1 from section_meetings x join sections s on s.id = x.section_id
            where s.semester_id = v_sec.semester_id and s.instructor_id = v_sec.instructor_id
              and s.id <> p_section and x.day_of_week = v_day
              and x.start_time < v_end and v_start < x.end_time
              and not _shared_slot(s.course_id, v_sec.course_id, x.day_of_week, v_day,
                                   x.start_time, v_start, x.end_time, v_end)) then
            raise exception 'instructor_conflict';
        end if;
        if v_room is not null and exists (
            select 1 from section_meetings x join sections s on s.id = x.section_id
            where s.semester_id = v_sec.semester_id and s.id <> p_section and lower(x.room) = lower(v_room)
              and x.day_of_week = v_day and x.start_time < v_end and v_start < x.end_time
              and not _shared_slot(s.course_id, v_sec.course_id, x.day_of_week, v_day,
                                   x.start_time, v_start, x.end_time, v_end)) then
            raise exception 'room_conflict';
        end if;

        insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room, staff)
        values (p_section, v_day, v_start, v_end, v_kind::meeting_kind, v_room, v_staff);
    end loop;
    return 'ok';
exception when others then
    if sqlerrm in ('invalid_meeting', 'instructor_conflict', 'room_conflict') then return sqlerrm; end if;
    raise;
end;
$$;

-- ── قراءة قيم الجدول ─────────────────────────────────────────────────────────────────────────
-- اليوم: 0 = الأحد ... 6 = السبت (زي section_meetings)، بالإنجليزي أو العربي أو رقم
create or replace function _parse_day(p text)
returns int
language sql
immutable
as $$
    select case
        when v ~ '^[0-6]$' then v::int
        when v in ('sunday', 'sun', 'الأحد', 'الاحد', 'احد', 'أحد') then 0
        when v in ('monday', 'mon', 'الاثنين', 'الإثنين', 'الاتنين', 'اتنين', 'اثنين') then 1
        when v in ('tuesday', 'tue', 'tues', 'الثلاثاء', 'الثلاثا', 'التلات', 'ثلاثاء') then 2
        when v in ('wednesday', 'wed', 'الأربعاء', 'الاربعاء', 'الاربع', 'أربعاء', 'اربعاء') then 3
        when v in ('thursday', 'thu', 'thur', 'thurs', 'الخميس', 'خميس') then 4
        when v in ('friday', 'fri', 'الجمعة', 'الجمعه', 'جمعة') then 5
        when v in ('saturday', 'sat', 'السبت', 'سبت') then 6
    end
    from (select lower(trim(coalesce(p, ''))) v) x;
$$;

-- النوع: محاضرة / سكشن (تمارين) / معمل. لو فاضي بيتخمن من القاعة: L.. محاضرة، S.. سكشن، Lab أو C.. معمل
create or replace function _parse_meeting_kind(p_kind text, p_room text)
returns text
language sql
immutable
as $$
    select case
        when k in ('lecture', 'lec', 'l', 'محاضرة', 'محاضره') then 'lecture'
        when k in ('tutorial', 'tut', 'section', 'sec', 's', 'exercise', 'سكشن', 'تمارين', 'تمرين') then 'tutorial'
        when k in ('lab', 'laboratory', 'practical', 'معمل', 'عملي') then 'lab'
        when k <> '' then null
        when r ~* 'lab' or r ~* '^c\s*\d' then 'lab'
        when r ~* '^s\s*\d' then 'tutorial'
        else 'lecture'
    end
    from (select lower(trim(coalesce(p_kind, ''))) k, trim(coalesce(p_room, '')) r) x;
$$;

-- الاسم من غير مسافات ولا علامات، عشان "Logic Design-I" و"Logic Design I" يبقوا واحد
create or replace function _title_key(p text)
returns text
language sql
immutable
as $$
    select regexp_replace(lower(coalesce(p, '')), '[^a-z0-9؀-ۿ]', '', 'g');
$$;

revoke execute on function _parse_day(text) from public, anon, authenticated;
revoke execute on function _parse_meeting_kind(text, text) from public, anon, authenticated;
revoke execute on function _title_key(text) from public, anon, authenticated;

-- ── الاستيراد ───────────────────────────────────────────────────────────────────────────────
-- p_rows: [{course, program, group, section, kind, day, start, end, room, staff, capacity}]
--   course: كود المادة أو اسمها (الاسم بيتدور عليه في خطة program لو اتكتب)
--   group: اسم المجموعة (كل مجموعة = شعبة للمادة)، أو section: رقم الشعبة
--   start/end: 09:00 و 10:30، أو start = "9:00 - 10:30"
-- الشعب اللي في الملف مواعيدها بتتبدل باللي في الملف، والشعب التانية بتفضل زي ما هي.
-- p_skip_unknown: المواد اللي مش موجودة في النظام بتتسيب (ملاحظة) بدل ما توقف الملف.
create or replace function admin_import_timetable(
    p_semester int,
    p_rows jsonb,
    p_dry_run boolean default true,
    p_skip_unknown boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path to 'public'
as $$
declare
    v_total    int;
    r          record;
    v_row      jsonb;
    i          int := 0;
    v_course   text;
    v_prog     int;
    v_cid      int;
    v_n        int;
    v_result   text;
    v_note     text;
    v_name     text;
    v_day      int;
    v_start    time;
    v_end      time;
    v_kind     text;
    v_cap      int;
    v_secno    int;
    v_grp      text;
    v_t        text;
    v_errors   jsonb := '[]';
    v_notes    jsonb := '[]';
    v_new      int := 0;
    v_updated  int := 0;
    v_meetings int := 0;
    v_skipped  int := 0;
    v_sid      int;
    v_enrolled int;
    v_failed   int;
begin
    if not is_operator() then return jsonb_build_object('result', 'not_allowed'); end if;
    if not exists (select 1 from semesters where id = p_semester) then
        return jsonb_build_object('result', 'semester_not_found');
    end if;
    if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows) = 0 then
        return jsonb_build_object('result', 'empty');
    end if;
    v_total := jsonb_array_length(p_rows);
    if v_total > 5000 then return jsonb_build_object('result', 'too_many'); end if;

    drop table if exists _tt;
    create temp table _tt (
        rn int, course_id int, code text, title text, grp text, sec_no int, kind text,
        day int, st time, en time, room text, staff text, cap int,
        result text, section_id int
    ) on commit drop;

    -- 1) كل صف لوحده
    for v_row in select * from jsonb_array_elements(p_rows) loop
        i := i + 1;
        v_result := 'ok'; v_note := null; v_cid := null; v_prog := null;
        v_course := trim(coalesce(v_row->>'course', ''));
        v_grp := nullif(trim(coalesce(v_row->>'group', '')), '');
        v_t := nullif(trim(coalesce(v_row->>'program', '')), '');
        if v_t is not null then
            select id into v_prog from programs where lower(code) = lower(v_t);
            if v_prog is null then v_result := case when p_skip_unknown then 'skipped' else 'program_not_found' end; end if;
        end if;

        if v_result = 'ok' and v_course = '' then v_result := 'course_not_found'; end if;
        if v_result = 'ok' then
            -- الكود (بمسافة أو من غيرها)
            select id into v_cid from courses
             where upper(replace(code, ' ', '')) = upper(replace(v_course, ' ', ''));
            if v_cid is null then
                -- الاسم بالظبط، جوه خطة البرنامج لو اتكتب
                select count(*), min(c.id) into v_n, v_cid from courses c
                 where _title_key(c.title) = _title_key(v_course)
                   and (v_prog is null or exists (select 1 from program_courses pc
                                                  where pc.program_id = v_prog and pc.course_id = c.id));
                if v_n > 1 then v_result := 'ambiguous_course'; v_cid := null;
                elsif v_n = 0 then
                    v_cid := null;
                    -- اسم شبهه (غلطة إملائية): أقرب مادة لو مفيش غيرها قريب منها
                    select c.id into v_cid
                      from courses c
                     where extensions.similarity(lower(c.title), lower(v_course)) >= 0.55
                       and (v_prog is null or exists (select 1 from program_courses pc
                                                      where pc.program_id = v_prog and pc.course_id = c.id))
                     order by extensions.similarity(lower(c.title), lower(v_course)) desc
                     limit 1;
                    if v_cid is not null and (
                        select count(*) from courses c
                         where extensions.similarity(lower(c.title), lower(v_course))
                               >= (select extensions.similarity(lower(title), lower(v_course)) - 0.05
                                     from courses where id = v_cid)
                           and (v_prog is null or exists (select 1 from program_courses pc
                                                          where pc.program_id = v_prog and pc.course_id = c.id))) > 1 then
                        v_result := 'ambiguous_course'; v_cid := null;
                    elsif v_cid is not null then
                        v_note := 'course_guessed';
                        -- كلمة في اسم الملف ملهاش شبيه في اسم المادة (زي Optical) = مش هي
                        if exists (select 1 from regexp_split_to_table(lower(v_course), '[^a-z0-9]+') w
                                    where length(w) >= 4
                                      and not exists (select 1 from courses c2,
                                                             regexp_split_to_table(lower(c2.title), '[^a-z0-9]+') t
                                                       where c2.id = v_cid and extensions.similarity(w, t) >= 0.4)) then
                            v_cid := null; v_note := null;
                            v_result := case when p_skip_unknown then 'skipped' else 'course_not_found' end;
                        end if;
                    else
                        v_result := case when p_skip_unknown then 'skipped' else 'course_not_found' end;
                    end if;
                end if;
            end if;
        end if;

        -- اليوم والوقت والنوع
        v_day := _parse_day(v_row->>'day');
        if v_result = 'ok' and v_day is null then v_result := 'invalid_day'; end if;
        begin
            v_t := trim(coalesce(v_row->>'start', ''));
            if coalesce(trim(v_row->>'end'), '') = '' and v_t ~ '-' then
                v_start := trim(split_part(v_t, '-', 1))::time;
                v_end := trim(split_part(v_t, '-', 2))::time;
            else
                v_start := v_t::time;
                v_end := trim(v_row->>'end')::time;
            end if;
            if v_end <= v_start then raise exception 'x'; end if;
        exception when others then
            v_start := null; v_end := null;
            if v_result = 'ok' then v_result := 'invalid_time'; end if;
        end;
        v_kind := _parse_meeting_kind(v_row->>'kind', v_row->>'room');
        if v_result = 'ok' and v_kind is null then v_result := 'invalid_meeting'; end if;

        begin
            v_cap := nullif(trim(coalesce(v_row->>'capacity', '')), '')::int;
            v_secno := nullif(trim(coalesce(v_row->>'section', '')), '')::int;
            if v_cap is not null and v_cap < 1 or v_secno is not null and v_secno < 1 then raise exception 'x'; end if;
        exception when others then
            v_cap := null; v_secno := null;
            if v_result = 'ok' then v_result := 'invalid_value'; end if;
        end;
        if v_result = 'ok' and v_grp is null and v_secno is null then v_result := 'group_missing'; end if;

        select code, title into v_t, v_name from courses where id = v_cid;
        insert into _tt values (i, v_cid, coalesce(v_t, v_course), coalesce(v_name, v_course), v_grp, v_secno, v_kind,
                                v_day, v_start, v_end, nullif(trim(coalesce(v_row->>'room', '')), ''),
                                nullif(trim(coalesce(v_row->>'staff', '')), ''), v_cap, v_result, null);
        if v_result = 'skipped' then
            v_skipped := v_skipped + 1;
            v_notes := v_notes || jsonb_build_object('row', i, 'code', v_course, 'name', coalesce(v_grp, ''), 'result', 'skipped_unknown');
        elsif v_result <> 'ok' then
            v_errors := v_errors || jsonb_build_object('row', i, 'code', v_course, 'name', coalesce(v_grp, ''), 'result', v_result);
        elsif v_note is not null then
            v_notes := v_notes || jsonb_build_object('row', i, 'code', v_t, 'name', v_course || ' → ' || v_name, 'result', v_note);
        end if;
    end loop;

    -- 2) التطبيق جوه block بيترجع لو فحص بس أو فيه غلط
    if jsonb_array_length(v_errors) = 0 then
        begin
            for r in select course_id, coalesce(lower(grp), '#' || sec_no) k, min(grp) grp, min(sec_no) sec_no, max(cap) cap,
                            min(rn) first_row
                       from _tt where result = 'ok' group by 1, 2 order by 1, min(rn) loop
                v_sid := null;
                if r.sec_no is not null then
                    select id into v_sid from sections
                     where course_id = r.course_id and semester_id = p_semester and section_no = r.sec_no;
                else
                    select id into v_sid from sections
                     where course_id = r.course_id and semester_id = p_semester and lower(group_name) = lower(r.grp)
                     order by section_no limit 1;
                end if;

                if v_sid is null then
                    insert into sections (course_id, semester_id, section_no, capacity, group_name)
                    values (r.course_id, p_semester,
                            coalesce(r.sec_no, (select coalesce(max(section_no), 0) + 1 from sections
                                                 where course_id = r.course_id and semester_id = p_semester)),
                            coalesce(r.cap, 40), r.grp)
                    returning id into v_sid;
                    v_new := v_new + 1;
                else
                    select enrolled_count into v_enrolled from sections where id = v_sid;
                    if r.cap is not null and r.cap < v_enrolled then
                        v_errors := v_errors || jsonb_build_object('row', r.first_row, 'code',
                            (select code from courses where id = r.course_id), 'name', coalesce(r.grp, ''),
                            'result', 'capacity_below_enrolled');
                    end if;
                    update sections set capacity = coalesce(r.cap, capacity), group_name = coalesce(r.grp, group_name)
                     where id = v_sid;
                    v_updated := v_updated + 1;
                end if;

                update _tt set section_id = v_sid
                 where result = 'ok' and course_id = r.course_id and coalesce(lower(grp), '#' || sec_no) = r.k;
                delete from section_meetings where section_id = v_sid;
            end loop;

            -- المواعيد (الصف المكرر لنفس الشعبة بيتحسب مرة)
            insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room, staff)
            select distinct on (section_id, day, st, en) section_id, day, st, en, kind::meeting_kind, room, staff
              from _tt where result = 'ok'
             order by section_id, day, st, en, rn;
            get diagnostics v_meetings = row_count;

            -- مدرس الشعبة: لو اسم دكتور المحاضرة هو اسم مرشد واحد بالظبط
            update sections s set instructor_id = p.id
              from (select t.section_id, min(t.staff) staff from _tt t
                     where t.result = 'ok' and t.kind = 'lecture' and t.staff is not null group by 1) l
              join lateral (select pr.id from profiles pr
                             where pr.role = 'advisor'
                               and lower(regexp_replace(pr.full_name, '\s+', ' ', 'g'))
                                   = lower(regexp_replace(l.staff, '\s+', ' ', 'g'))) p on true
             where s.id = l.section_id and s.instructor_id is null
               and (select count(*) from profiles pr where pr.role = 'advisor'
                     and lower(regexp_replace(pr.full_name, '\s+', ' ', 'g'))
                         = lower(regexp_replace(l.staff, '\s+', ' ', 'g'))) = 1;

            -- ميعادين متداخلين لنفس الشعبة
            for r in select distinct on (a.rn) a.rn, a.code, coalesce(a.grp, '') grp
                       from _tt a join _tt b on b.section_id = a.section_id and b.rn <> a.rn
                        and b.day = a.day and a.st < b.en and b.st < a.en
                        and not (a.st = b.st and a.en = b.en)
                      where a.result = 'ok' and b.result = 'ok' loop
                v_errors := v_errors || jsonb_build_object('row', r.rn, 'code', r.code, 'name', r.grp, 'result', 'invalid_meeting');
            end loop;

            -- القاعة: نفس القاعة ونفس الوقت لمادتين مختلفتين (أو نفس المادة بميعاد مختلف) في الترم ده
            for r in select distinct on (t.rn) t.rn, t.code, coalesce(t.grp, '') grp, c2.code other
                       from _tt t
                       join section_meetings x on x.section_id <> t.section_id and lower(x.room) = lower(t.room)
                        and x.day_of_week = t.day and x.start_time < t.en and t.st < x.end_time
                       join sections s2 on s2.id = x.section_id and s2.semester_id = p_semester
                       join courses c2 on c2.id = s2.course_id
                      where t.result = 'ok' and t.room is not null
                        and not _shared_slot(t.course_id, s2.course_id, t.day, x.day_of_week, t.st, x.start_time, t.en, x.end_time)
                      order by t.rn loop
                v_errors := v_errors || jsonb_build_object('row', r.rn, 'code', r.code,
                    'name', r.grp || ' ⇄ ' || r.other, 'result', 'room_conflict');
            end loop;

            -- ملاحظة: نفس المجموعة عندها مادتين في نفس الوقت (الطالب مش هيقدر ياخدهم مع بعض)
            for r in select distinct on (a.rn) a.rn, a.code, coalesce(a.grp, '') grp, b.code other
                       from _tt a join _tt b on lower(b.grp) = lower(a.grp) and b.course_id <> a.course_id
                        and b.day = a.day and a.st < b.en and b.st < a.en
                      where a.result = 'ok' and b.result = 'ok' and a.rn < b.rn
                      order by a.rn loop
                v_notes := v_notes || jsonb_build_object('row', r.rn, 'code', r.code,
                    'name', r.grp || ' ⇄ ' || r.other, 'result', 'group_conflict');
            end loop;

            if p_dry_run or jsonb_array_length(v_errors) > 0 then
                raise exception 'timetable_rollback';
            end if;
        exception when others then
            if sqlerrm <> 'timetable_rollback' then raise; end if;
        end;
    end if;

    select count(distinct (e->>'row')) into v_failed from jsonb_array_elements(v_errors) e;
    return jsonb_build_object(
        'result', 'ok',
        'dry_run', p_dry_run,
        'applied', not p_dry_run and v_failed = 0,
        'total', v_total,
        'failed', v_failed,
        'rows', v_errors,
        'notes', v_notes,
        'sections', jsonb_build_object(
            'new_sections', jsonb_build_object('total', v_new, 'failed', 0),
            'updated_sections', jsonb_build_object('total', v_updated, 'failed', 0),
            'meetings', jsonb_build_object('total', v_meetings, 'failed', 0),
            'skipped_rows', jsonb_build_object('total', v_skipped, 'failed', 0)));
end;
$$;

revoke execute on function admin_import_timetable(int, jsonb, boolean, boolean) from public, anon;
grant execute on function admin_import_timetable(int, jsonb, boolean, boolean) to authenticated;

-- ── الطالب: المجموعة، والمواد اللي في طلبه ومتعارضة مع الشعبة ─────────────────────────────────
drop function if exists my_offered_sections();
create function my_offered_sections()
returns table(section_id integer, course_id integer, code text, title text, credits integer, kind course_kind,
              phase program_phase, requirement requirement_type, elective_group text, section_no integer,
              capacity integer, enrolled_count integer, already_passed boolean, my_status enrollment_status,
              on_waitlist boolean, eligibility text, meetings jsonb, prerequisites jsonb, plan_year integer,
              plan_term integer, group_name text, conflicts_with jsonb)
language sql
stable security definer
set search_path to 'public'
as $$
    select s.id, c.id, c.code, c.title, c.credits, c.kind, pc.phase, pc.requirement, eg.name,
           s.section_no, s.capacity, s.enrolled_count,
           has_passed(auth.uid(), c.id),
           (select e.status from enrollments e
             where e.section_id = s.id and e.student_id = auth.uid()
               and e.status in ('requested', 'enrolled') limit 1),
           exists (select 1 from waitlist w where w.section_id = s.id and w.student_id = auth.uid()),
           check_eligibility(auth.uid(), s.id),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                        'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room, 'staff', m.staff)
                      order by m.day_of_week, m.start_time)
                     from section_meetings m where m.section_id = s.id), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'code', p.code, 'title', p.title,
                        'passed', has_passed(auth.uid(), p.id, cp.min_grade)) order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id and (cp.program_id is null or cp.program_id = st.program_id)), '[]'::jsonb),
           pc.plan_year::int, pc.plan_term::int,
           s.group_name,
           coalesce((select jsonb_agg(distinct c2.code)
                       from section_meetings m1
                       join section_meetings m2 on m2.day_of_week = m1.day_of_week
                                               and m1.start_time < m2.end_time and m2.start_time < m1.end_time
                       join enrollments e on e.section_id = m2.section_id
                       join sections s2   on s2.id = e.section_id
                       join courses c2    on c2.id = s2.course_id
                      where m1.section_id = s.id and e.student_id = auth.uid()
                        and e.status in ('requested', 'enrolled')
                        and s2.semester_id = s.semester_id and s2.course_id <> c.id), '[]'::jsonb)
    from sections s
    join semesters sm        on sm.id = s.semester_id and sm.is_current
    join courses c           on c.id = s.course_id
    join students st         on st.id = auth.uid()
    join program_courses pc  on pc.program_id = st.program_id and pc.course_id = c.id
    left join elective_groups eg on eg.id = pc.elective_group_id
    where student_regulation_published(auth.uid())
    order by pc.plan_year nulls last, pc.plan_term, pc.phase, c.code, s.section_no;
$$;
revoke execute on function my_offered_sections() from public, anon;
grant execute on function my_offered_sections() to authenticated;

drop function if exists staff_sections(integer);
create function staff_sections(p_semester integer default null)
returns table(section_id integer, semester_id integer, course_id integer, code text, title text, credits integer,
              section_no integer, instructor_id uuid, instructor_name text, capacity integer, enrolled_count integer,
              confirmed_count bigint, waitlist_count bigint, meetings jsonb, group_name text)
language plpgsql
stable security definer
set search_path to 'public'
as $$
begin
    if not (is_operator() or current_user_role() = 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select s.id, s.semester_id, c.id, c.code, c.title, c.credits, s.section_no,
           s.instructor_id, ins.full_name, s.capacity, s.enrolled_count,
           (select count(*) from enrollments e where e.section_id = s.id and e.status = 'enrolled'),
           (select count(*) from waitlist w where w.section_id = s.id),
           coalesce((select jsonb_agg(jsonb_build_object(
                        'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                        'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room, 'staff', m.staff)
                      order by m.day_of_week, m.start_time)
                     from section_meetings m where m.section_id = s.id), '[]'::jsonb),
           s.group_name
    from sections s
    join courses c on c.id = s.course_id
    left join profiles ins on ins.id = s.instructor_id
    where staff_sees_course(c.id) and s.semester_id = coalesce(p_semester, (select id from semesters where is_current))
    order by c.code, s.section_no;
end;
$$;
revoke execute on function staff_sections(integer) from public, anon;
grant execute on function staff_sections(integer) to authenticated;

-- باقي الأماكن اللي بترجّع المواعيد (السلة، طلبات المرشد والمنسق، شعب الدكتور...): 'staff' مع القاعة
do $$
declare f record; v_def text; v_new text;
begin
    for f in select p.oid from pg_proc p
              where p.pronamespace = 'public'::regnamespace
                and p.proname not in ('my_offered_sections', 'staff_sections')
                and pg_get_functiondef(p.oid) like '%''room'', m.room)%' loop
        v_def := pg_get_functiondef(f.oid);
        v_new := replace(v_def, '''room'', m.room)', '''room'', m.room, ''staff'', m.staff)');
        execute v_new;
    end loop;
end $$;
