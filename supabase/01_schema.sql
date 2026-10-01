-- =====================================================================
-- نظام تسجيل المواد الإلكتروني — مخطط قاعدة البيانات (PostgreSQL / Supabase)
-- مبني على لائحة الساعات المعتمدة — كلية الهندسة، الجامعة الحديثة MTI
-- الترتيب: 01_schema → 02_functions → 03_rls → 04_seed
-- =====================================================================

-- ---------- الأنواع (Enums) ----------
create type user_role          as enum ('student', 'advisor', 'coordinator', 'admin', 'instructor');
create type term_type          as enum ('fall', 'spring', 'summer');
create type course_kind        as enum ('regular', 'project', 'training', 'zero_credit');
create type program_phase      as enum ('preparatory', 'basic', 'specialized');
create type requirement_type   as enum ('compulsory', 'elective');
create type meeting_kind       as enum ('lecture', 'tutorial', 'lab');
create type request_status     as enum ('draft', 'pending_advisor', 'pending_coordinator', 'approved', 'rejected');
create type enrollment_status  as enum ('requested', 'enrolled', 'dropped', 'withdrawn', 'rejected');

-- ---------- المستخدمين ----------
-- في Supabase جدول auth.users موجود تلقائيًا، و profiles بيكمله ببيانات الجامعة
create table profiles (
    id               uuid primary key references auth.users(id) on delete cascade,
    role             user_role not null,
    university_code  text not null unique,          -- الكود الجامعي أو كود الموظف
    full_name        text not null,
    phone            text,
    fcm_token        text,                          -- لإشعارات Firebase
    created_at       timestamptz not null default now()
);

-- ---------- البرامج والخطة الدراسية ----------
create table programs (
    id                    serial primary key,
    code                  text not null unique,     -- مثال: COMM
    name_ar               text not null,
    name_en               text not null,
    total_credits         int  not null,            -- 171 حسب مادة 10
    min_credits_per_term  int,                      -- اللائحة لم تحدده (مادة 13) — يُملأ لاحقًا
    max_main_terms        int  not null default 20  -- الحد الأقصى لمدة الدراسة (مادة 8)
);

create table courses (
    id              serial primary key,
    code            text not null unique,           -- MATH 101
    title           text not null,
    credits         int  not null check (credits >= 0),
    lecture_hours   int  not null default 0,
    exercise_hours  int  not null default 0,
    lab_hours       int  not null default 0,
    kind            course_kind not null default 'regular',
    counts_in_gpa   boolean not null default true   -- التدريب ومواد صفر ساعات لا تدخل المعدل
);

create table elective_groups (
    id           serial primary key,
    program_id   int  not null references programs(id) on delete cascade,
    code         text not null,
    name         text not null,
    phase        program_phase not null,
    min_credits  int  not null,                     -- الحد الأدنى المطلوب من المجموعة
    unique (program_id, code)
);

-- المواد داخل خطة كل برنامج (نفس المادة ممكن تكون في أكتر من برنامج)
create table program_courses (
    program_id         int not null references programs(id) on delete cascade,
    course_id          int not null references courses(id)  on delete cascade,
    phase              program_phase not null,
    requirement        requirement_type not null,
    elective_group_id  int references elective_groups(id),
    primary key (program_id, course_id),
    check ((requirement = 'elective') = (elective_group_id is not null))
);

create table course_prerequisites (
    course_id        int  not null references courses(id) on delete cascade,
    prerequisite_id  int  not null references courses(id) on delete cascade,
    min_grade        text not null default 'D',     -- أقل تقدير للنجاح (مادة 19)
    primary key (course_id, prerequisite_id),
    check (course_id <> prerequisite_id)
);

-- ---------- التقديرات (مواد 17 و 19) ----------
create table grade_scale (
    letter          text primary key,               -- A, A-, ..., F, P, FW, I, W
    points          numeric(3,2),                   -- null للتقديرات اللي ملهاش نقاط
    min_percent     numeric(5,2),
    max_percent     numeric(5,2),
    is_passing      boolean not null,
    counts_in_gpa   boolean not null,
    description     text
);

-- ---------- الطلاب ----------
create table students (
    id                   uuid primary key references profiles(id) on delete cascade,
    program_id           int  not null references programs(id),
    advisor_id           uuid references profiles(id),
    admission_semester   int,                                   -- FK تُضاف بعد semesters
    status               text not null default 'active'         -- active / postponed / withdrawn / dismissed / graduated
);

-- ---------- الفصول الدراسية ومواعيدها (مواد 7 و 9 و 13 و 14) ----------
create table semesters (
    id                     serial primary key,
    academic_year          text not null,          -- 2026/2027
    term                   term_type not null,
    starts_on              date not null,
    ends_on                date not null,
    registration_opens     date not null,          -- خريف: 3 أسابيع قبل البداية، ربيع/صيف: أسبوع
    late_registration_end  date not null,          -- تسجيل متأخر أسبوع بموافقة المرشد
    add_deadline           date not null,          -- الأسبوع الأول (الصيف: 3 أيام)
    drop_deadline          date not null,          -- نهاية الأسبوع الثاني (الصيف: الأول)
    withdraw_deadline      date not null,          -- 10 أسابيع (الصيف: 5)
    is_current             boolean not null default false,
    unique (academic_year, term)
);
create unique index one_current_semester on semesters (is_current) where is_current;

alter table students
    add constraint students_admission_semester_fk
    foreign key (admission_semester) references semesters(id);

-- ---------- السكاشن والمواعيد ----------
create table sections (
    id              serial primary key,
    course_id       int  not null references courses(id),
    semester_id     int  not null references semesters(id),
    section_no      int  not null,
    instructor_id   uuid references profiles(id),
    capacity        int  not null check (capacity > 0),
    enrolled_count  int  not null default 0 check (enrolled_count >= 0),
    unique (course_id, semester_id, section_no),
    check (enrolled_count <= capacity)
);

create table section_meetings (
    id           serial primary key,
    section_id   int  not null references sections(id) on delete cascade,
    day_of_week  int  not null check (day_of_week between 0 and 6),  -- 0 = الأحد
    start_time   time not null,
    end_time     time not null,
    kind         meeting_kind not null default 'lecture',
    room         text,
    check (end_time > start_time)
);

-- ---------- طلبات التسجيل (موافقة المرشد ثم اعتماد المنسق — مادة 7) ----------
create table registration_requests (
    id                          serial primary key,
    student_id                  uuid not null references students(id) on delete cascade,
    semester_id                 int  not null references semesters(id),
    status                      request_status not null default 'draft',
    graduation_extra_allowed    boolean not null default false,  -- مادة إضافية للتخرج (مادة 9-ت)
    submitted_at                timestamptz,
    advisor_id                  uuid references profiles(id),
    advisor_decided_at          timestamptz,
    advisor_note                text,
    coordinator_id              uuid references profiles(id),
    coordinator_decided_at      timestamptz,
    coordinator_note            text,
    created_at                  timestamptz not null default now(),
    unique (student_id, semester_id)
);

create table enrollments (
    id              serial primary key,
    request_id      int  not null references registration_requests(id) on delete cascade,
    student_id      uuid not null references students(id) on delete cascade,
    section_id      int  not null references sections(id),
    is_improvement  boolean not null default false,  -- تحسين مادة سبق النجاح فيها (مادة 16)
    status          enrollment_status not null default 'requested',
    added_at        timestamptz not null default now(),
    changed_at      timestamptz
);
-- مينفعش الطالب يكون في نفس السكشن مرتين وهو نشط
create unique index enrollments_active_unique
    on enrollments (student_id, section_id)
    where status in ('requested', 'enrolled');

create table waitlist (
    id          serial primary key,
    section_id  int  not null references sections(id) on delete cascade,
    student_id  uuid not null references students(id) on delete cascade,
    created_at  timestamptz not null default now(),
    unique (section_id, student_id)
);

-- ---------- السجل الأكاديمي: كل محاولة صف مستقل (مادة 16 و 21) ----------
create table course_attempts (
    id              serial primary key,
    student_id      uuid not null references students(id) on delete cascade,
    course_id       int  not null references courses(id),
    semester_id     int  not null references semesters(id),
    enrollment_id   int  references enrollments(id),
    percent         numeric(5,2),
    grade           text references grade_scale(letter),   -- null لحد ما النتيجة تتعلن
    is_improvement  boolean not null default false,
    unique (student_id, course_id, semester_id)
);

-- ---------- الإنذارات الأكاديمية (مادة 20) ----------
create table academic_warnings (
    student_id     uuid not null references students(id) on delete cascade,
    semester_id    int  not null references semesters(id),
    semester_gpa   numeric(4,2) not null,
    created_at     timestamptz not null default now(),
    primary key (student_id, semester_id)
);

-- ---------- الإشعارات ----------
create table notifications (
    id          serial primary key,
    user_id     uuid not null references profiles(id) on delete cascade,
    title       text not null,
    body        text not null,
    read_at     timestamptz,
    created_at  timestamptz not null default now()
);

-- ---------- فهارس للأداء ----------
create index on sections (semester_id);
create index on section_meetings (section_id);
create index on enrollments (student_id);
create index on enrollments (section_id);
create index on course_attempts (student_id);
create index on registration_requests (status);
create index on students (advisor_id);
create index on notifications (user_id) where read_at is null;
