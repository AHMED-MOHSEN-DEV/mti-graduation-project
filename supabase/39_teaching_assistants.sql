-- 39) المعيد بيراجع طلب التسجيل قبل المرشد.
--
-- الطالب وهو بيبعت الطلب بيختار معيد (من المعيدين اللي على برنامجه)، والطلب بيروح pending_assistant.
-- المعيد يا إما يبعته للمرشد (pending_advisor) بملاحظة اختيارية، يا إما يرجّعه للطالب (draft) بملاحظة
-- إجبارية، والطالب يعدّل ويبعته تاني. لو مفيش ولا معيد على برنامج الطالب، الطلب بيروح للمرشد على طول.
-- نطاق المعيد: staff_programs (زي المنسق)، وفاضية = كل البرامج.
--
-- ⚠️ الجزء الأول (القيم الجديدة في الـ enums) لازم يتشغل في transaction لوحده قبل الباقي.

-- ============ الجزء الأول ============
alter type user_role add value if not exists 'assistant';
alter type request_status add value if not exists 'pending_assistant' before 'pending_advisor';

-- ============ الجزء التاني ============
alter table registration_requests
    add column if not exists assistant_id uuid references profiles(id),
    add column if not exists assistant_decided_at timestamptz,
    add column if not exists assistant_note text check (length(assistant_note) <= 1000);

-- المعيدين اللي ينفعوا لبرنامج معين
create or replace function _assistants_for(p_program int) returns setof uuid
language sql stable security definer set search_path = public as $$
    select p.id from profiles p
    where p.role = 'assistant'
      and (not exists (select 1 from staff_programs sp where sp.user_id = p.id)
           or exists (select 1 from staff_programs sp where sp.user_id = p.id and sp.program_id = p_program));
$$;
revoke execute on function _assistants_for(int) from public, anon, authenticated;

-- المعيدين اللي الطالب يقدر يختار منهم
create or replace function my_assistants()
returns table (assistant_id uuid, university_code text, full_name text)
language sql stable security definer set search_path = public as $$
    select p.id, p.university_code, p.full_name
    from students s
    join profiles p on p.id in (select _assistants_for(s.program_id))
    where s.id = auth.uid()
    order by p.full_name;
$$;
revoke execute on function my_assistants() from public, anon;
grant execute on function my_assistants() to authenticated;

-- إرسال الطلب: بالمعيد اللي اختاره الطالب
drop function if exists submit_request(text);
create or replace function submit_request(p_note text default null, p_assistant uuid default null)
returns text
language plpgsql security definer set search_path = public as $$
declare r registration_requests%rowtype; v_advisor uuid; v_program int;
begin
    select rr.* into r from registration_requests rr join semesters s on s.id = rr.semester_id
    where rr.student_id = auth.uid() and s.is_current;
    if not found or r.status <> 'draft' then return 'no_draft_request'; end if;
    if not exists (select 1 from enrollments where request_id = r.id and status = 'requested') then
        return 'empty_request';
    end if;
    select advisor_id, program_id into v_advisor, v_program from students where id = r.student_id;

    if p_assistant is not null then
        if p_assistant not in (select _assistants_for(v_program)) then return 'assistant_not_found'; end if;
        update registration_requests
        set status = 'pending_assistant', submitted_at = now(), assistant_id = p_assistant,
            assistant_note = null, assistant_decided_at = null,
            student_note = nullif(left(trim(coalesce(p_note, '')), 500), '')
        where id = r.id;
        perform notify(p_assistant, 'طلب تسجيل محتاج مراجعتك', 'فيه طالب اختارك تراجع طلب تسجيله قبل المرشد.',
                       'Registration request to review', 'A student chose you to review their registration request before the advisor.');
        return 'ok';
    end if;

    if exists (select 1 from _assistants_for(v_program)) then return 'assistant_required'; end if;

    update registration_requests
    set status = 'pending_advisor', submitted_at = now(), assistant_id = null,
        assistant_note = null, assistant_decided_at = null,
        student_note = nullif(left(trim(coalesce(p_note, '')), 500), '')
    where id = r.id;
    if v_advisor is not null then
        perform notify(v_advisor, 'طلب تسجيل جديد', 'فيه طالب بعت طلب تسجيل محتاج مراجعتك.',
                       'New registration request', 'A student sent a registration request that needs your review.');
    end if;
    return 'ok';
end;
$$;
revoke execute on function submit_request(text, uuid) from public, anon;
grant execute on function submit_request(text, uuid) to authenticated;

-- قرار المعيد: يبعته للمرشد، أو يرجّعه للطالب بملاحظة
create or replace function assistant_decide(p_request int, p_forward boolean, p_note text default null)
returns text
language plpgsql security definer set search_path = public as $$
declare r registration_requests%rowtype; v_note text := nullif(left(trim(coalesce(p_note, '')), 1000), '');
        v_advisor uuid;
begin
    if current_user_role() is distinct from 'assistant' then return 'not_allowed'; end if;
    select * into r from registration_requests where id = p_request and assistant_id = auth.uid();
    if not found then return 'not_allowed'; end if;
    if r.status <> 'pending_assistant' then return 'wrong_status'; end if;
    if not p_forward and v_note is null then return 'note_required'; end if;

    update registration_requests
    set assistant_decided_at = now(), assistant_note = v_note,
        status = case when p_forward then 'pending_advisor'::request_status else 'draft'::request_status end
    where id = p_request;

    if p_forward then
        select advisor_id into v_advisor from students where id = r.student_id;
        if v_advisor is not null then
            perform notify(v_advisor, 'طلب تسجيل جديد', 'المعيد راجع طلب تسجيل طالب وبعته لك.',
                           'New registration request', 'A teaching assistant reviewed a student''s request and sent it to you.');
        end if;
        perform notify(r.student_id, 'المعيد راجع طلبك', 'المعيد بعت طلبك للمرشد الأكاديمي.',
                       'Your request was reviewed', 'The teaching assistant sent your request to your academic advisor.');
    else
        perform notify(r.student_id, 'المعيد رجّعلك الطلب', v_note,
                       'Your request was returned', v_note);
    end if;
    return 'ok';
end;
$$;
revoke execute on function assistant_decide(int, boolean, text) from public, anon;
grant execute on function assistant_decide(int, boolean, text) to authenticated;

-- طلبات المعيد: نفس شكل advisor_requests، المنتظرة قراره الأول ثم اللي قرر فيها
create or replace function assistant_requests()
returns table (request_id int, status request_status, submitted_at timestamptz, advisor_note text,
               coordinator_note text, graduation_extra_allowed boolean, student_id uuid,
               university_code text, full_name text, program_name text, gpa numeric,
               earned_credits int, program_credits int, level text, semester jsonb,
               total_credits int, max_credits int, items jsonb, student_note text, notes jsonb)
language plpgsql stable security definer set search_path = public as $$
begin
    if current_user_role() is distinct from 'assistant' then raise exception 'not_allowed'; end if;
    return query
    select r.id, r.status, r.submitted_at, r.advisor_note, r.coordinator_note, r.graduation_extra_allowed,
           st.id, p.university_code, p.full_name, loc_name(pr.name_ar, pr.name_en),
           student_gpa(st.id), earned_credits(st.id), pr.total_credits, student_level(st.id),
           jsonb_build_object('academic_year', sm.academic_year, 'term', sm.term, 'add_deadline', sm.add_deadline),
           registered_credits(st.id, sm.id), max_credits(st.id, sm.id),
           coalesce((
               select jsonb_agg(jsonb_build_object(
                          'enrollment_id', e.id, 'status', e.status, 'is_improvement', e.is_improvement,
                          'section_id', s.id, 'section_no', s.section_no,
                          'code', c.code, 'title', c.title, 'credits', c.credits,
                          'meetings', coalesce((select jsonb_agg(jsonb_build_object(
                                          'day', m.day_of_week, 'start', to_char(m.start_time, 'HH24:MI'),
                                          'end', to_char(m.end_time, 'HH24:MI'), 'kind', m.kind, 'room', m.room)
                                        order by m.day_of_week, m.start_time)
                                       from section_meetings m where m.section_id = s.id), '[]'::jsonb))
                      order by c.code)
               from enrollments e
               join sections s on s.id = e.section_id
               join courses c on c.id = s.course_id
               where e.request_id = r.id and e.status in ('requested', 'enrolled', 'rejected')), '[]'::jsonb),
           r.student_note, _request_notes(r.id)
    from registration_requests r
    join students st on st.id = r.student_id
    join profiles p on p.id = st.id
    join programs pr on pr.id = st.program_id
    join semesters sm on sm.id = r.semester_id and sm.is_current
    where r.assistant_id = auth.uid()
      and (r.status = 'pending_assistant' or r.assistant_decided_at is not null)
    order by (r.status = 'pending_assistant') desc, r.submitted_at desc nulls last, p.university_code;
end;
$$;
revoke execute on function assistant_requests() from public, anon;
grant execute on function assistant_requests() to authenticated;

-- تعديلات على دوال موجودة
do $$
declare f record; v_def text; v_new text; v_pat text;
begin
    for f in
        select * from (values
            -- المرشد مبيشوفش الطلب وهو عند المعيد
            ('advisor_requests', $p$where st.advisor_id = auth.uid() and r.status <> 'draft'$p$,
             $r$where st.advisor_id = auth.uid() and r.status not in ('draft', 'pending_assistant')$r$),
            -- ملاحظة المعيد بتظهر للمرشد والمنسق أول الملاحظات
            ('_request_notes', $p$return v_notes;$p$,
             $r$select case when rr.assistant_decided_at is not null and rr.assistant_note is not null
                        then jsonb_build_array(jsonb_build_object('kind', 'assistant', 'text', rr.assistant_note,
                                                                  'name', ap.full_name))
                        else '[]'::jsonb end || v_notes
      into v_notes
    from registration_requests rr left join profiles ap on ap.id = rr.assistant_id
    where rr.id = p_request;
    return v_notes;$r$),
            -- الطالب بيشوف المعيد وملاحظته (لو رجّعله الطلب)
            ('my_registration', $p$'student_note', student_note,$p$,
             $r$'student_note', student_note, 'assistant_id', assistant_id, 'assistant_note', assistant_note,
                        'assistant_decided_at', assistant_decided_at,
                        'assistant_name', (select full_name from profiles where id = req.assistant_id),$r$),
            -- المعيد بيشوف خطة الطالب اللي بيراجع طلبه
            ('admin_student_plan', $p$advisor_id = auth.uid())) then$p$,
             $r$advisor_id = auth.uid())
            or exists (select 1 from registration_requests where student_id = p_student and assistant_id = auth.uid())) then$r$),
            ('staff_sees_student', $p$and staff_sees_program(s.program_id)));$p$,
             $r$and staff_sees_program(s.program_id)))
        or (current_user_role() = 'assistant'
            and exists (select 1 from registration_requests r where r.student_id = p_student and r.assistant_id = auth.uid()));$r$),
            -- نطاق المعيد: برامجه (فاضية = الكل)
            ('my_scope', $p$when 'coordinator' then staff_sees_program(p.id)$p$,
             $r$when 'coordinator' then staff_sees_program(p.id)
            when 'assistant' then p.id in (select sp.program_id from staff_programs sp where sp.user_id = auth.uid())
                                  or not exists (select 1 from staff_programs sp where sp.user_id = auth.uid())$r$),
            -- مسئول النظام بيحدد برامج المعيد زي المنسق
            ('sm_set_staff_programs', $p$<> 'coordinator' then return 'not_a_coordinator';$p$,
             $r$not in ('coordinator', 'assistant') then return 'not_a_coordinator';$r$)
        ) as t(fn, pattern, repl)
    loop
        select pg_get_functiondef(p.oid) into v_def
        from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = f.fn;
        v_pat := replace(regexp_replace(f.pattern, '([().*+?\[\]|^$])', '\\\1', 'g'), ' ', '\s+');
        if v_def is null or v_def !~ v_pat then
            raise exception 'marker not found in %: %', f.fn, f.pattern;
        end if;
        v_new := regexp_replace(v_def, v_pat, f.repl);
        execute v_new;
    end loop;
end;
$$;
