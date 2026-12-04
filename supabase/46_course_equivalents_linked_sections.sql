-- 46: جدول محاضرات موحد للوائح: طلاب اللائحة القديمة بيحضروا مع طلاب اللائحة الجديدة (نفس الشعبة والمواعيد والدكاترة والمعيدين).
--
-- * course_equivalents (معادلة المواد): course_id (المادة اللي بتحضر مع) ← taught_with (المادة اللي ليها الشعب في الجدول).
--   المادة تتربط بمادة واحدة بس، والمادة اللي بتستضيف مينفعش تبقى هي نفسها تابعة (من غير سلاسل).
-- * sections.linked_to: شعبة المادة التابعة اللي بتمشي ورا شعبة الأصل (الاستضافة). بتتعمل لوحدها في نفس المجموعة،
--   ومواعيدها ومدرسها ومجموعتها نسخة من الأصل وبتتحدث لوحدها (trigger) مع أي تعديل أو رفع جدول.
--   الطالب بيسجل في شعبة مادته هو (خطته ودرجاته زي ما هي)، والسعة لكل شعبة لوحدها.
-- * _shared_slot: المادتين المربوطتين في نفس الميعاد بالظبط = نفس المحاضرة (مش تعارض قاعة ولا مدرس).
-- * الشعبة المربوطة مبتتعدلش مواعيدها لوحدها (linked_section): التعديل على الأصل.
-- * admin_course_equivalents() / admin_equivalence_suggestions() / admin_set_course_equivalent(p_course, p_taught_with).
-- * staff_sections: linked_to و linked_codes (الأصل: أكواد المواد اللي بتحضر معاه، التابعة: كود الأصل).

create table if not exists course_equivalents (
    course_id    int primary key references courses(id) on delete cascade,
    taught_with  int not null references courses(id) on delete cascade,
    created_at   timestamptz not null default now(),
    check (course_id <> taught_with)
);
create index if not exists course_equivalents_taught_with on course_equivalents (taught_with);
alter table course_equivalents enable row level security;
revoke all on course_equivalents from public, anon, authenticated;

alter table sections add column if not exists linked_to int references sections(id) on delete set null;
create index if not exists sections_linked_to on sections (linked_to);

-- نفس المحاضرة: نفس اليوم والوقت، ونفس المادة أو مادتين مربوطين (مباشرة أو تابعين لنفس الأصل)
create or replace function _shared_slot(p_course_a int, p_course_b int, p_day_a int, p_day_b int,
                                        p_start_a time, p_start_b time, p_end_a time, p_end_b time)
returns boolean
language sql
stable
set search_path to 'public'
as $$
    select p_day_a = p_day_b and p_start_a = p_start_b and p_end_a = p_end_b
       and (p_course_a = p_course_b
            or exists (select 1 from course_equivalents q
                        where (q.course_id = p_course_a and q.taught_with = p_course_b)
                           or (q.course_id = p_course_b and q.taught_with = p_course_a))
            or exists (select 1 from course_equivalents q1 join course_equivalents q2 on q2.taught_with = q1.taught_with
                        where q1.course_id = p_course_a and q2.course_id = p_course_b));
$$;
revoke execute on function _shared_slot(int, int, int, int, time, time, time, time) from public, anon, authenticated;

-- ── مزامنة الشعب المربوطة بشعبة أصل ─────────────────────────────────────────────────────────
create or replace function _sync_linked_sections(p_host int)
returns void
language plpgsql
security definer
set search_path to 'public'
as $$
declare
    h        sections%rowtype;
    e        record;
    v_mirror int;
begin
    select * into h from sections where id = p_host;
    if h.id is null or h.linked_to is not null then return; end if;

    for e in select q.course_id from course_equivalents q where q.taught_with = h.course_id loop
        select id into v_mirror from sections where linked_to = h.id and course_id = e.course_id;
        if v_mirror is null then
            insert into sections (course_id, semester_id, section_no, capacity, group_name, instructor_id, linked_to)
            values (e.course_id, h.semester_id,
                    (select coalesce(max(section_no), 0) + 1 from sections
                      where course_id = e.course_id and semester_id = h.semester_id),
                    h.capacity, h.group_name, h.instructor_id, h.id)
            returning id into v_mirror;
        else
            update sections set group_name = h.group_name, instructor_id = h.instructor_id
             where id = v_mirror
               and (group_name is distinct from h.group_name or instructor_id is distinct from h.instructor_id);
        end if;
        delete from section_meetings where section_id = v_mirror;
        insert into section_meetings (section_id, day_of_week, start_time, end_time, kind, room, staff)
        select v_mirror, day_of_week, start_time, end_time, kind, room, staff
          from section_meetings where section_id = h.id;
    end loop;

    -- مادة اتفك ربطها: شعبتها بتتشال لو مفيهاش حد، وغير كده بتفضل شعبة عادية بمواعيدها
    delete from sections s
     where s.linked_to = h.id
       and not exists (select 1 from course_equivalents q where q.course_id = s.course_id and q.taught_with = h.course_id)
       and not exists (select 1 from enrollments where section_id = s.id)
       and not exists (select 1 from waitlist where section_id = s.id);
    update sections s set linked_to = null
     where s.linked_to = h.id
       and not exists (select 1 from course_equivalents q where q.course_id = s.course_id and q.taught_with = h.course_id);
end;
$$;
revoke execute on function _sync_linked_sections(int) from public, anon, authenticated;

create or replace function _section_meetings_sync()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $$
begin
    -- التغييرات اللي المزامنة نفسها بتعملها مبتنادهاش تاني
    if pg_trigger_depth() > 1 then return null; end if;
    if tg_op in ('INSERT', 'UPDATE') then
        perform _sync_linked_sections(new.section_id);
    end if;
    if tg_op = 'DELETE' or (tg_op = 'UPDATE' and old.section_id <> new.section_id) then
        perform _sync_linked_sections(old.section_id);
    end if;
    return null;
end;
$$;
revoke execute on function _section_meetings_sync() from public, anon, authenticated;

drop trigger if exists section_meetings_sync on section_meetings;
create trigger section_meetings_sync
after insert or update or delete on section_meetings
for each row execute function _section_meetings_sync();

create or replace function _sections_sync()
returns trigger
language plpgsql
security definer
set search_path to 'public'
as $$
begin
    if pg_trigger_depth() > 1 or new.linked_to is not null then return null; end if;
    if new.instructor_id is distinct from old.instructor_id or new.group_name is distinct from old.group_name then
        perform _sync_linked_sections(new.id);
    end if;
    return null;
end;
$$;
revoke execute on function _sections_sync() from public, anon, authenticated;

drop trigger if exists sections_sync on sections;
create trigger sections_sync
after update of instructor_id, group_name on sections
for each row execute function _sections_sync();

-- شعب الأصل في الفصل الحالي والفصول الجاية لمادة: بتتزامن بعد تغيير المعادلة
create or replace function _sync_course_hosts(p_course int)
returns void
language plpgsql
security definer
set search_path to 'public'
as $$
declare s record;
begin
    for s in select x.id from sections x join semesters m on m.id = x.semester_id
              where x.course_id = p_course and x.linked_to is null
                and (m.is_current or m.starts_on >= current_date) loop
        perform _sync_linked_sections(s.id);
    end loop;
end;
$$;
revoke execute on function _sync_course_hosts(int) from public, anon, authenticated;

-- ── إدارة المعادلة (الأدمن) ─────────────────────────────────────────────────────────────────
-- لوائح المادة: أكواد اللوائح اللي المادة في خطط برامجها
create or replace function _course_regulations(p_course int)
returns text
language sql
stable
set search_path to 'public'
as $$
    select string_agg(distinct r.code, ', ' order by r.code)
      from program_courses pc join programs p on p.id = pc.program_id join regulations r on r.id = p.regulation_id
     where pc.course_id = p_course;
$$;
revoke execute on function _course_regulations(int) from public, anon, authenticated;

create or replace function admin_course_equivalents()
returns table(course_id int, code text, title text, regulations text,
              taught_with int, with_code text, with_title text, with_regulations text, linked_sections bigint)
language plpgsql
stable security definer
set search_path to 'public'
as $$
begin
    if not is_operator() then raise exception 'not_allowed'; end if;
    return query
    select q.course_id, c.code, c.title, _course_regulations(c.id),
           q.taught_with, w.code, w.title, _course_regulations(w.id),
           (select count(*) from sections s join sections h on h.id = s.linked_to
             where s.course_id = q.course_id and h.course_id = q.taught_with
               and s.semester_id = (select id from semesters where is_current))
      from course_equivalents q
      join courses c on c.id = q.course_id
      join courses w on w.id = q.taught_with
     order by w.code, c.code;
end;
$$;
revoke execute on function admin_course_equivalents() from public, anon;
grant execute on function admin_course_equivalents() to authenticated;

-- اقتراحات: كل مادة في خطة (مش مربوطة ومش ليها شعب في الفصل الحالي) وأقرب مادة ليها شعب في الفصل الحالي
-- من لائحة تانية، بتشابه الاسم ≥ 0.45. الاقتراح مبيتطبقش غير لما الأدمن يأكده.
create or replace function admin_equivalence_suggestions()
returns table(course_id int, code text, title text, regulations text,
              taught_with int, with_code text, with_title text, with_regulations text, score numeric)
language plpgsql
stable security definer
set search_path to 'public'
as $$
begin
    if not is_operator() then raise exception 'not_allowed'; end if;
    return query
    with cur as (select id from semesters where is_current),
    hosts as (
        select distinct c.id, c.code, c.title
          from sections s join courses c on c.id = s.course_id
         where s.semester_id = (select id from cur) and s.linked_to is null
           and not exists (select 1 from course_equivalents q where q.course_id = c.id)),
    cands as (
        select distinct c.id, c.code, c.title
          from program_courses pc join courses c on c.id = pc.course_id
         where not exists (select 1 from course_equivalents q where q.course_id = c.id or q.taught_with = c.id)
           and not exists (select 1 from sections s where s.course_id = c.id and s.semester_id = (select id from cur))),
    pairs as (
        select k.id k_id, k.code k_code, k.title k_title, h.id h_id, h.code h_code, h.title h_title,
               extensions.similarity(lower(k.title), lower(h.title)) sim,
               row_number() over (partition by k.id order by extensions.similarity(lower(k.title), lower(h.title)) desc, h.code) rn
          from cands k cross join hosts h
         where extensions.similarity(lower(k.title), lower(h.title)) >= 0.45
           -- لائحتين مختلفتين: مفيش برنامج فيه المادتين مع بعض
           and not exists (select 1 from program_courses a join program_courses b on b.program_id = a.program_id
                            where a.course_id = k.id and b.course_id = h.id))
    select p.k_id, p.k_code, p.k_title, _course_regulations(p.k_id),
           p.h_id, p.h_code, p.h_title, _course_regulations(p.h_id), round(p.sim::numeric, 2)
      from pairs p where p.rn = 1
     order by p.sim desc, p.k_code;
end;
$$;
revoke execute on function admin_equivalence_suggestions() from public, anon;
grant execute on function admin_equivalence_suggestions() to authenticated;

-- p_taught_with = null بيشيل الربط. الأكواد: ok / not_allowed / not_found / same_course / chained
create or replace function admin_set_course_equivalent(p_course int, p_taught_with int)
returns text
language plpgsql
security definer
set search_path to 'public'
as $$
declare v_old int;
begin
    if not is_operator() then return 'not_allowed'; end if;
    if not exists (select 1 from courses where id = p_course)
       or (p_taught_with is not null and not exists (select 1 from courses where id = p_taught_with)) then
        return 'not_found';
    end if;
    select taught_with into v_old from course_equivalents where course_id = p_course;

    if p_taught_with is null then
        delete from course_equivalents where course_id = p_course;
    else
        if p_taught_with = p_course then return 'same_course'; end if;
        -- من غير سلاسل: الأصل مش تابع لحد، والتابع مش أصل لحد
        if exists (select 1 from course_equivalents where course_id = p_taught_with)
           or exists (select 1 from course_equivalents where taught_with = p_course) then
            return 'chained';
        end if;
        insert into course_equivalents (course_id, taught_with) values (p_course, p_taught_with)
        on conflict (course_id) do update set taught_with = excluded.taught_with, created_at = now();
        perform _sync_course_hosts(p_taught_with);
    end if;
    if v_old is not null and v_old is distinct from p_taught_with then
        perform _sync_course_hosts(v_old);
    end if;
    return 'ok';
end;
$$;
revoke execute on function admin_set_course_equivalent(int, int) from public, anon;
grant execute on function admin_set_course_equivalent(int, int) to authenticated;

-- ── الشعبة المربوطة مبتتعدلش مواعيدها لوحدها، والشعب المربوطة مبتتحسبش في التعارض (نسخة من الأصل) ─────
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
    if v_sec.linked_to is not null then return 'linked_section'; end if;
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
              and s.id <> p_section and s.linked_to is null and x.day_of_week = v_day
              and x.start_time < v_end and v_start < x.end_time
              and not _shared_slot(s.course_id, v_sec.course_id, x.day_of_week, v_day,
                                   x.start_time, v_start, x.end_time, v_end)) then
            raise exception 'instructor_conflict';
        end if;
        if v_room is not null and exists (
            select 1 from section_meetings x join sections s on s.id = x.section_id
            where s.semester_id = v_sec.semester_id and s.id <> p_section and s.linked_to is null
              and lower(x.room) = lower(v_room)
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
    if v_src.linked_to is not null then
        return jsonb_build_object('result', 'linked_section', 'applied', false);
    end if;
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

    if v_course = v_src.course_id then
        v_target := v_src.id;
        v_instr := v_src.instructor_id;
    else
        select id, instructor_id into v_target, v_instr from sections
         where semester_id = v_src.semester_id and course_id = v_course and linked_to is null
           and group_name is not distinct from v_src.group_name
         order by section_no limit 1;
        v_create := v_target is null;
    end if;

    -- ── أخطاء (الشعب المربوطة نسخة من أصلها فمبتتحسبش) ──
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
           and s.linked_to is null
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
           and s.id is distinct from v_target and s.linked_to is null and x.day_of_week = v_day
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
           and s.linked_to is null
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

    -- الطلاب اللي في الشعبة (والشعب المربوطة بيها) وعندهم مادة تانية في الوقت الجديد
    if v_target is not null then
        select count(distinct e.student_id), jsonb_agg(distinct c.code) into v_n, v_codes
          from enrollments e
          join enrollments o on o.student_id = e.student_id and o.id <> e.id and o.status in ('requested', 'enrolled')
          join sections os on os.id = o.section_id and os.id <> v_target and os.linked_to is distinct from v_target
          join courses c on c.id = os.course_id
          join section_meetings x on x.section_id = os.id
         where (e.section_id = v_target or e.section_id in (select id from sections where linked_to = v_target))
           and e.status in ('requested', 'enrolled')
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

    if v_target <> v_src.id
       and not exists (select 1 from section_meetings where section_id = v_src.id)
       and not exists (select 1 from enrollments where section_id = v_src.id)
       and not exists (select 1 from waitlist where section_id = v_src.id) then
        delete from sections where id = v_src.id;
    end if;

    return jsonb_build_object('result', 'ok', 'applied', true, 'warnings', v_warn, 'section_id', v_target);
end;
$$;

-- حذف شعبة أصل: الشعب المربوطة اللي مفيهاش حد بتتشال معاها، والباقي بيفضل شعب عادية
do $$
declare
    v_def text := pg_get_functiondef('admin_delete_section(int)'::regprocedure);
    v_new text;
begin
    v_new := replace(v_def, '    delete from sections where id = p_id;',
        '    delete from sections s where s.linked_to = p_id' || chr(10)
        || '       and not exists (select 1 from enrollments where section_id = s.id)' || chr(10)
        || '       and not exists (select 1 from waitlist where section_id = s.id);' || chr(10)
        || '    delete from sections where id = p_id;');
    if v_new = v_def then raise exception 'admin_delete_section: marker not found'; end if;
    execute v_new;
end $$;

-- ── staff_sections: الربط ────────────────────────────────────────────────────────────────────
drop function if exists staff_sections(integer);
create function staff_sections(p_semester integer default null)
returns table(section_id integer, semester_id integer, course_id integer, code text, title text, credits integer,
              section_no integer, instructor_id uuid, instructor_name text, capacity integer, enrolled_count integer,
              confirmed_count bigint, waitlist_count bigint, meetings jsonb, group_name text,
              linked_to integer, linked_codes jsonb)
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
           s.group_name,
           s.linked_to,
           case when s.linked_to is not null
                then (select jsonb_build_array(hc.code) from sections h join courses hc on hc.id = h.course_id
                       where h.id = s.linked_to)
                else coalesce((select jsonb_agg(lc.code order by lc.code) from sections l
                                 join courses lc on lc.id = l.course_id where l.linked_to = s.id), '[]'::jsonb)
           end
    from sections s
    join courses c on c.id = s.course_id
    left join profiles ins on ins.id = s.instructor_id
    where staff_sees_course(c.id) and s.semester_id = coalesce(p_semester, (select id from semesters where is_current))
    order by c.code, s.section_no;
end;
$$;
revoke execute on function staff_sections(integer) from public, anon;
grant execute on function staff_sections(integer) to authenticated;
