-- =====================================================================
-- 08_admin_prerequisites.sql — إدارة المتطلبات السابقة من صفحة الأدمن
-- الحماية جوه الداتابيز: مفيش متطلب دائري، ومفيش تقدير نجاح غير صالح،
-- حتى لو حد حاول يعدل الجدول مباشرة
-- =====================================================================

-- التقدير المطلوب لازم يكون تقدير نجاح موجود في جدول التقديرات
alter table course_prerequisites
    add constraint course_prerequisites_min_grade_fk
    foreign key (min_grade) references grade_scale(letter);

-- هل إضافة (p_prereq متطلب لـ p_course) هتعمل دايرة؟
-- يعني: هل p_course موجودة أصلًا في سلسلة المتطلبات بتاعة p_prereq؟
create or replace function prerequisite_creates_cycle(p_course int, p_prereq int)
returns boolean language sql stable security definer set search_path = public as $$
    with recursive chain(id) as (
        select prerequisite_id from course_prerequisites where course_id = p_prereq
        union
        select cp.prerequisite_id from course_prerequisites cp join chain on cp.course_id = chain.id
    )
    select p_course = p_prereq or exists (select 1 from chain where id = p_course);
$$;

create or replace function trg_prevent_prerequisite_cycle()
returns trigger language plpgsql set search_path = public as $$
begin
    if tg_op = 'UPDATE' and new.course_id = old.course_id and new.prerequisite_id = old.prerequisite_id then
        return new;   -- تعديل التقدير بس، مفيش تغيير في الشكل
    end if;
    if prerequisite_creates_cycle(new.course_id, new.prerequisite_id) then
        raise exception 'cycle_detected' using errcode = 'check_violation';
    end if;
    return new;
end;
$$;

create trigger prevent_prerequisite_cycle
    before insert or update on course_prerequisites
    for each row execute function trg_prevent_prerequisite_cycle();

-- ---------- functions صفحة الأدمن ----------
-- الأكواد: ok / not_allowed / same_course / already_exists / not_found / invalid_grade / cycle_detected

create or replace function _valid_pass_grade(p_grade text)
returns boolean language sql stable security definer set search_path = public as $$
    select exists (select 1 from grade_scale where letter = p_grade and is_passing and points is not null);
$$;

create or replace function admin_add_prerequisite(p_course int, p_prerequisite int, p_min_grade text default 'D')
returns text language plpgsql security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'admin' then return 'not_allowed'; end if;
    if p_course = p_prerequisite then return 'same_course'; end if;
    if not exists (select 1 from courses where id = p_course)
       or not exists (select 1 from courses where id = p_prerequisite) then return 'not_found'; end if;
    if exists (select 1 from course_prerequisites where course_id = p_course and prerequisite_id = p_prerequisite) then
        return 'already_exists';
    end if;
    if not _valid_pass_grade(p_min_grade) then return 'invalid_grade'; end if;
    if prerequisite_creates_cycle(p_course, p_prerequisite) then return 'cycle_detected'; end if;

    insert into course_prerequisites (course_id, prerequisite_id, min_grade)
    values (p_course, p_prerequisite, p_min_grade);
    return 'ok';
end;
$$;

create or replace function admin_update_prerequisite_grade(p_course int, p_prerequisite int, p_min_grade text)
returns text language plpgsql security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'admin' then return 'not_allowed'; end if;
    if not _valid_pass_grade(p_min_grade) then return 'invalid_grade'; end if;
    update course_prerequisites set min_grade = p_min_grade
    where course_id = p_course and prerequisite_id = p_prerequisite;
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;

create or replace function admin_remove_prerequisite(p_course int, p_prerequisite int)
returns text language plpgsql security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'admin' then return 'not_allowed'; end if;
    delete from course_prerequisites where course_id = p_course and prerequisite_id = p_prerequisite;
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;

-- كل مواد البرنامج، ومع كل مادة: متطلباتها، والمواد اللي بتفتحها
-- p_program = null → كل المواد
create or replace function admin_prerequisite_map(p_program int default null)
returns table (
    course_id     int,
    code          text,
    title         text,
    credits       int,
    phase         program_phase,
    requirement   requirement_type,
    prerequisites jsonb,     -- [{course_id, code, title, min_grade}]
    unlocks       jsonb      -- [{course_id, code, title}]  المواد اللي المادة دي متطلب ليها
)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() not in ('admin', 'coordinator') then raise exception 'not_allowed'; end if;
    return query
    select c.id, c.code, c.title, c.credits, pc.phase, pc.requirement,
           coalesce((select jsonb_agg(jsonb_build_object('course_id', p.id, 'code', p.code,
                                                          'title', p.title, 'min_grade', cp.min_grade)
                                      order by p.code)
                     from course_prerequisites cp join courses p on p.id = cp.prerequisite_id
                     where cp.course_id = c.id), '[]'::jsonb),
           coalesce((select jsonb_agg(jsonb_build_object('course_id', d.id, 'code', d.code, 'title', d.title)
                                      order by d.code)
                     from course_prerequisites cp join courses d on d.id = cp.course_id
                     where cp.prerequisite_id = c.id), '[]'::jsonb)
    from courses c
    left join program_courses pc on pc.course_id = c.id
                                and pc.program_id = coalesce(p_program, pc.program_id)
    where p_program is null or pc.program_id = p_program
    order by pc.phase nulls last, c.code;
end;
$$;

-- لو الأدمن اختار مادة، هل تنفع تبقى متطلب ليها؟ (عشان القائمة تستبعد اللي هيعمل دايرة)
create or replace function admin_prerequisite_candidates(p_course int)
returns table (course_id int, code text, title text, allowed boolean, reason text)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'admin' then raise exception 'not_allowed'; end if;
    return query
    select c.id, c.code, c.title,
           case when c.id = p_course then false
                when exists (select 1 from course_prerequisites x where x.course_id = p_course and x.prerequisite_id = c.id) then false
                when prerequisite_creates_cycle(p_course, c.id) then false
                else true end,
           case when c.id = p_course then 'same_course'
                when exists (select 1 from course_prerequisites x where x.course_id = p_course and x.prerequisite_id = c.id) then 'already_exists'
                when prerequisite_creates_cycle(p_course, c.id) then 'cycle_detected'
                else null end
    from courses c
    order by c.code;
end;
$$;

revoke execute on function prerequisite_creates_cycle(int, int), _valid_pass_grade(text),
                           trg_prevent_prerequisite_cycle()
    from public, anon, authenticated;
grant execute on function admin_add_prerequisite(int, int, text), admin_update_prerequisite_grade(int, int, text),
                          admin_remove_prerequisite(int, int), admin_prerequisite_map(int),
                          admin_prerequisite_candidates(int)
    to authenticated;
revoke execute on function admin_add_prerequisite(int, int, text), admin_update_prerequisite_grade(int, int, text),
                           admin_remove_prerequisite(int, int), admin_prerequisite_map(int),
                           admin_prerequisite_candidates(int)
    from public, anon;
