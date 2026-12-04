-- 48: القسم (التخصص الرئيسي) فوق البرامج (التخصص الفرعي)، عشان الشعب والجدول يتعرضوا قسم ← برنامج.
-- departments + programs.department_id (فاضي = من غير قسم). my_scope بترجع قسم كل برنامج.
-- الإدارة من الكتالوج (is_admin): sm_save_department / sm_delete_department / sm_set_program_department.

create table if not exists departments (
    id      serial primary key,
    code    text not null unique check (code ~ '^[A-Z0-9_-]{2,20}$'),
    name_ar text not null check (trim(name_ar) <> ''),
    name_en text not null check (trim(name_en) <> '')
);
alter table departments enable row level security;
drop policy if exists "read catalog" on departments;
create policy "read catalog" on departments for select to authenticated using (true);
revoke all on departments from public, anon, authenticated;
grant select on departments to authenticated;

alter table programs add column if not exists department_id int references departments(id) on delete set null;

-- كل البرامج الحالية (اتصالات وتحكم، اللائحتين) تبع قسم الكهرباء
insert into departments (code, name_ar, name_en)
values ('ELEC', 'الهندسة الكهربائية', 'Electrical Engineering')
on conflict (code) do nothing;
update programs set department_id = (select id from departments where code = 'ELEC')
where department_id is null;

-- قسم: إضافة أو تعديل
create or replace function sm_save_department(p_id int, p_code text, p_name_ar text, p_name_en text)
returns table (result text, saved_id int)
language plpgsql security definer set search_path = public as $$
declare
    v_code   text := upper(trim(coalesce(p_code, '')));
    v_result text := 'ok';
    v_id     int  := p_id;
begin
    if not is_admin() then v_result := 'not_allowed';
    elsif v_code !~ '^[A-Z0-9_-]{2,20}$' then v_result := 'invalid_code';
    elsif trim(coalesce(p_name_ar, '')) = '' or trim(coalesce(p_name_en, '')) = '' then v_result := 'invalid_name';
    elsif exists (select 1 from departments where code = v_code and id is distinct from p_id) then v_result := 'code_exists';
    elsif p_id is not null and not exists (select 1 from departments where id = p_id) then v_result := 'not_found';
    end if;

    if v_result = 'ok' then
        if p_id is null then
            insert into departments (code, name_ar, name_en) values (v_code, trim(p_name_ar), trim(p_name_en))
            returning id into v_id;
        else
            update departments set code = v_code, name_ar = trim(p_name_ar), name_en = trim(p_name_en)
            where id = p_id;
        end if;
    end if;
    return query select v_result, case when v_result = 'ok' then v_id end;
end;
$$;
revoke execute on function sm_save_department(int, text, text, text) from public, anon;
grant execute on function sm_save_department(int, text, text, text) to authenticated;

-- حذف قسم: برامجه بتفضل، من غير قسم
create or replace function sm_delete_department(p_id int)
returns text
language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    delete from departments where id = p_id;
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;
revoke execute on function sm_delete_department(int) from public, anon;
grant execute on function sm_delete_department(int) to authenticated;

-- قسم البرنامج (null = من غير قسم)
create or replace function sm_set_program_department(p_program int, p_department int)
returns text
language plpgsql security definer set search_path = public as $$
begin
    if not is_admin() then return 'not_allowed'; end if;
    if p_department is not null and not exists (select 1 from departments where id = p_department) then
        return 'department_not_found';
    end if;
    update programs set department_id = p_department where id = p_program;
    if not found then return 'not_found'; end if;
    return 'ok';
end;
$$;
revoke execute on function sm_set_program_department(int, int) from public, anon;
grant execute on function sm_set_program_department(int, int) to authenticated;

-- my_scope: قسم كل برنامج
do $$
declare v_def text; v_pat text;
begin
    select pg_get_functiondef('my_scope'::regproc) into v_def;
    v_pat := $p$'published', r.is_published\)$p$;
    if v_def !~ v_pat then raise exception 'marker not found in my_scope'; end if;
    v_def := regexp_replace(v_def, v_pat,
        $r$'published', r.is_published,
                'department_id', d.id, 'department_code', d.code,
                'department_name', loc_name(d.name_ar, d.name_en))$r$);
    v_pat := $p$join regulations r on r\.id = p\.regulation_id\),$p$;
    if v_def !~ v_pat then raise exception 'marker 2 not found in my_scope'; end if;
    v_def := regexp_replace(v_def, v_pat,
        $r$join regulations r on r.id = p.regulation_id
            left join departments d on d.id = p.department_id),$r$);
    execute v_def;
end;
$$;
