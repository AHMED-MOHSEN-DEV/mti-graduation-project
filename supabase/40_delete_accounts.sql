-- 40: حذف حساب (طالب أو موظف) بتنبيه.
-- مسئول النظام بيشوف الأول إيه اللي هيتمسح (sm_user_delete_impact)، وبعدين يأكد بكتابة كود الحساب (sm_delete_user).
-- الطالب: بتتفك أماكنه في الشعب (وبيترقى اللي في الانتظار)، وبعدين درجاته وطلباته وإنذاراته وإشعاراته بتتمسح معاه.
-- الموظف: طلابه بيبقوا من غير مرشد، وشعبه من غير مدرس، والطلبات اللي راجعها بتفضل من غير اسمه.
-- الحذف بيتسجل في account_deletions (مين اتمسح ومين مسحه وإمتى).

create table if not exists account_deletions (
    id              bigserial primary key,
    university_code text not null,
    full_name       text not null,
    role            user_role not null,
    summary         jsonb not null default '{}'::jsonb,
    deleted_by      uuid references profiles(id) on delete set null,
    deleted_at      timestamptz not null default now()
);
alter table account_deletions enable row level security;
revoke all on account_deletions from public, anon, authenticated;

-- اللي هيتأثر لو الحساب اتمسح
create or replace function sm_user_delete_impact(p_user uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare v_p profiles%rowtype;
begin
    if not is_system_manager() then
        return jsonb_build_object('result', 'not_allowed');
    end if;
    select * into v_p from profiles where id = p_user;
    if not found then
        return jsonb_build_object('result', 'user_not_found');
    end if;
    return jsonb_build_object(
        'result', case
            when p_user = auth.uid() then 'cannot_delete_self'
            when v_p.role = 'system_manager'
                 and (select count(*) from profiles where role = 'system_manager') <= 1
                then 'last_system_manager'
            else 'ok' end,
        'university_code', v_p.university_code,
        'full_name', v_p.full_name,
        'role', v_p.role,
        -- الطالب
        'grades', (select count(*) from course_attempts where student_id = p_user and grade is not null),
        'enrollments', (select count(*) from enrollments
                        where student_id = p_user and status in ('requested', 'enrolled')),
        'requests', (select count(*) from registration_requests where student_id = p_user),
        'warnings', (select count(*) from academic_warnings where student_id = p_user),
        -- الموظف
        'advisees', (select count(*) from students where advisor_id = p_user),
        'sections', (select count(*) from sections where instructor_id = p_user),
        'reviewed', (select count(*) from registration_requests
                     where p_user in (advisor_id, coordinator_id, assistant_id)),
        'pending_review', (select count(*) from registration_requests
                           where assistant_id = p_user and status = 'pending_assistant')
    );
end;
$$;

-- الحذف نفسه. p_confirm لازم يساوي كود الحساب.
create or replace function sm_delete_user(p_user uuid, p_confirm text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
    v_p       profiles%rowtype;
    v_impact  jsonb;
    v_e       record;
begin
    if not is_system_manager() then return 'not_allowed'; end if;
    select * into v_p from profiles where id = p_user for update;
    if not found then return 'user_not_found'; end if;
    if p_user = auth.uid() then return 'cannot_delete_self'; end if;
    if v_p.role = 'system_manager'
       and (select count(*) from profiles where role = 'system_manager') <= 1 then
        return 'last_system_manager';
    end if;
    if p_confirm is null or btrim(p_confirm) <> v_p.university_code then
        return 'confirm_mismatch';
    end if;

    v_impact := sm_user_delete_impact(p_user) - 'result' - 'university_code' - 'full_name' - 'role';

    -- أماكن الطالب في الشعب ترجع (واللي في الانتظار يترقى)
    for v_e in select id from enrollments
               where student_id = p_user and status in ('requested', 'enrolled') loop
        perform _release_seat(v_e.id, 'dropped');
    end loop;

    -- المراجعات اللي مستنية المعيد ده تروح للمرشد
    update registration_requests
       set status = 'pending_advisor', assistant_decided_at = now()
     where assistant_id = p_user and status = 'pending_assistant';

    update students set advisor_id = null where advisor_id = p_user;
    update sections set instructor_id = null where instructor_id = p_user;
    update registration_requests set advisor_id = null where advisor_id = p_user;
    update registration_requests set coordinator_id = null where coordinator_id = p_user;
    update registration_requests set assistant_id = null where assistant_id = p_user;

    insert into account_deletions (university_code, full_name, role, summary, deleted_by)
    values (v_p.university_code, v_p.full_name, v_p.role, v_impact, auth.uid());

    -- profiles و students وكل اللي تحتهم بيتمسحوا بالـ cascade
    delete from auth.users where id = p_user;
    return 'ok';
end;
$$;

revoke execute on function sm_user_delete_impact(uuid) from public, anon;
revoke execute on function sm_delete_user(uuid, text) from public, anon;
grant execute on function sm_user_delete_impact(uuid) to authenticated;
grant execute on function sm_delete_user(uuid, text) to authenticated;
