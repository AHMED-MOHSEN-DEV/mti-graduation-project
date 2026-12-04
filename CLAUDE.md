# نظام تسجيل المواد الإلكتروني — مشروع تخرج

تطبيق Flutter لتسجيل المواد في كلية الهندسة، الجامعة الحديثة للتكنولوجيا والمعلومات (MTI)،
مبني على لائحة الساعات المعتمدة 2007. البيانات التجريبية: برنامج هندسة الاتصالات (171 ساعة).

## المنصات
- **موبايل:** Android و iOS (بناء iOS محتاج جهاز Mac)
- **ديسكتوب:** Windows (وممكن macOS و Linux من نفس الكود)
- **ويب:** اختياري للأدمن
- نفس الكود لكل المنصات، وكل الشاشات لازم تكون responsive:
  - `< 600px` موبايل: `NavigationBar` تحت، وشاشة واحدة في المرة
  - `600–1024px` تابلت: `NavigationRail` على الجنب
  - `> 1024px` ديسكتوب: `NavigationRail` ممددة، وأقصى عرض للمحتوى. القائمة والتفاصيل (`ListDetailLayout`) جنب بعض **بس لو المساحة تكفي**
    (القائمة + 880)؛ غير كده لوح واحد: القائمة لوحدها، ولما تختار التفاصيل بالعرض كله وفوقها "رجوع للقائمة" و"القائمة" (بتطلع فوقها كـ `SlideOverPanel`).
    ممنوع لوحين مزنوقين جنب بعض: أي لوح جانبي (زي متطلبات مادة جنب الشجرة) يبقى `SlideOverPanel` فوق المحتوى
  - الـ breakpoints في ملف واحد في `core/`، وأي شاشة تستخدم widget موحد للـ layout بدل ما تحسب العرض بنفسها
  - الجداول (زي الجدول الأسبوعي) تتعرض بشكل مختلف: أيام في tabs على الموبايل، وجدول كامل على الديسكتوب
  - دعم الماوس والكيبورد على الديسكتوب (hover، Tab، Enter للإرسال)
- **الإشعارات:** FCM للموبايل. على الديسكتوب FCM مش مدعوم، فالإشعارات بتتعرض من جدول `notifications` عن طريق Supabase Realtime

## الـ Stack
- **Frontend:** Flutter (كل الأدوار على كل المنصات؛ شاشات المنسق والأدمن متصممة للديسكتوب أساسًا)
- **Backend:** Supabase (PostgreSQL + Auth + RLS + RPC functions)
- **State management:** flutter_riverpod
- **Routing:** go_router مع redirect حسب دور المستخدم
- **الإشعارات:** جدول `notifications` في الداتابيز، والـ Push لاحقًا عن طريق FCM + Edge Function

## قواعد أساسية للشغل
- قواعد التسجيل كلها موجودة في الداتابيز (`supabase/02_functions.sql`). **متكررهاش في Dart**.
  التطبيق بيعرض النتيجة بس ويترجم كود الرفض لرسالة مفهومة.
- أي كتابة على التسجيل بتحصل من خلال `supabase.rpc(...)` بس. الـ RLS بيمنع الـ insert المباشر.
- التطبيق بيستخدم `anon key` بس. ممنوع `service_role` في كود التطبيق.
- URL والـ key بيتقروا من `dev.json` في الفولدر الرئيسي، والتشغيل بيبقى كده:
  `flutter run --dart-define-from-file=dev.json`
  وفي الكود: `const String.fromEnvironment('SUPABASE_URL')` و `const String.fromEnvironment('SUPABASE_ANON_KEY')`.
  `dev.json` لازم يتضاف لـ `.gitignore`.
- مشروع Supabase: `hgttcbiiyhzzyekfcfmz` (الجداول والـ functions والبيانات متطبقة عليه بالفعل من ملفات `supabase/`).
- **اللغة:** الواجهة بالعربي والإنجليزي (RTL و LTR). كل نص ظاهر للمستخدم في `lib/l10n/app_ar.arb` (القالب) و`app_en.arb`،
  والكود بيتولّد بـ `flutter gen-l10n` (المخرج في `lib/l10n/gen/` ومتضاف للـ git). في الـ widgets: `context.l10n.key`. في أي كود من غير
  `BuildContext` (حالات، أدوار، تواريخ، رسائل الرفض): `tr.key` من `core/l10n/l10n.dart`، وبيتبع اللغة الحالية. **ممنوع نص عربي أو إنجليزي
  مكتوب في الكود**: أضف المفتاح للملفين بـ `dart run tool/l10n_add.dart strings.json` (JSON فيه `{"key": {"ar", "en"}}`) وبعدها `flutter gen-l10n` (الاتنين لازم يتطابقوا في المفاتيح والـ placeholders، والاختبار `localization_test.dart` بيتأكد).
  الرسالة اللي فيها أكتر من placeholder لازم تتسجل في ARB بـ `@key` و`placeholders` بترتيب ظهورها، لأن gen-l10n بيرتبهم أبجديًا غير كده.
  العربية هي الافتراضية، والاختيار بيتحفظ على الجهاز (`LocaleController`)، وزرار اللغة في شريط كل الأدوار وتغيير اللغة بيعيد بناء الشاشات.
  أسماء البرامج واللوائح بتيجي من الداتابيز بلغة المستخدم: التطبيق بيبعت `Accept-Language` والدالة `loc_name(ar, en)` بتختار، والإشعارات
  بتتخزن بالنسختين (`title`/`body` و`title_en`/`body_en`) والمستلم هو اللي بيحدد اللغة وقت العرض.
- أي تعديل على الداتابيز يبقى ملف migration جديد في `supabase/`، مش تعديل على ملف قديم اتشغل.
- أي function جديدة في `public` لازم يتعملها `revoke execute ... from public, anon`، لأن Supabase بيدي الـ anon صلاحية تلقائيًا.

## الأدوار
`student` · `assistant` (معيد) · `advisor` (مرشد أكاديمي) · `admin` (اسمه في الواجهة **الكنترول**) · `system_manager` (اسمه في الواجهة **IT**)

في الكلام والكود القديم "مدير النظام" = الكنترول و"مسئول النظام" = الـ IT.

- **مفيش منسق برنامج** (migration 47): الاعتماد النهائي بعد المرشد عند الكنترول (`admin`). قيمة `coordinator` لسه في الـ enum بس
  ممنوعة (`profiles_role_active`)، وإنشاء/استيراد حساب منسق بيرجع `invalid_role`، و`UserRole.tryParse('coordinator')` بترجع `admin`.
  الحالة `pending_coordinator` والدالتين `coordinator_requests` / `coordinator_decide` فضلوا بأسمائهم بس معناهم "عند الكنترول".
  `staff_programs` بقت للمعيدين بس (`sm_set_staff_programs` بترجع `not_an_assistant` لغيرهم). أي "منسق" تحت في الملف ده = الأدمن.

- **المعيد `assistant`** (migration 39): بيراجع طلب التسجيل قبل المرشد. الطالب بيختار المعيد وقت الإرسال (`my_assistants()`: المعيدين اللي
  `staff_programs` بتاعتهم فاضية أو فيها برنامجه)، ولو فيه معيدين لبرنامجه الاختيار إجباري (`assistant_required`). المعيد يا إما يرجّعه
  للطالب بملاحظة (`draft` والأماكن محجوزة، والملاحظة إجبارية) يا إما يبعته للمرشد (`pending_advisor`)، وملاحظته بتظهر للمرشد أول ملاحظة
  (`kind: 'assistant'`). شاشته `/assistant` (الطلبات بس)، وبيشوف خطة الطالب اللي طلبه عنده.

- **مفيش دور منفصل لعضو هيئة التدريس** (migration 37): الدكتور هو `advisor`، بيرشد طلابه وبيدرّس شعبه من نفس الحساب
  (تبويبات المرشد: الطلبات، طلابي، شعبي، الجدول تحت `/advisor/...`). قيمة `instructor` لسه في الـ enum بتاع الداتابيز بس مش مستخدمة،
  والاستيراد وإنشاء الحساب بيحولوها لـ `advisor`، و`UserRole.tryParse('instructor')` بترجع `advisor`. مدرس الشعبة لازم يكون مرشد.
- **عدد طلاب كل دكتور في الإشراف:** `profiles.advisor_capacity` (فاضي = من غير حد). تعيين طالب لمرشد مليان بيرفض `advisor_full`
  (`sm_create_user` / `sm_update_user` / الاستيراد)، والطلاب المحسوبين هم الـ `active` و`postponed`. من شاشة الحسابات زرار "الإشراف الأكاديمي": الضغط على دكتور بيفتح طلابه (شيل طالب، أو "إضافة طلاب" من قائمة أو بلصق عمود أكواد من Excel، فحص ثم تعيين)، وزرار الحد جنبه.

- **`admin`**: العمليات اليومية (الاعتماد، الفصول، الشعب، الإنذارات، الدرجات) **وإدارة اللوائح بالكامل**: إضافة لائحة جديدة
  (المعالج أو يدوي)، تعديل حدودها وقواعدها الأكاديمية، البرامج والمواد والخطط والمجموعات الاختيارية والمتطلبات، ونشرها/إخفاؤها.
  دوال الكتالوج (`sm_save_regulation` وأخواتها) بتشيك `is_admin()`، وفي التطبيق `UserRole.canEditCatalog`.
- **`system_manager`** (migration 33، أقل صلاحية): الحسابات، نقل البيانات، اللوائح والبرامج والمواد والخطط بس. **مش** بيعتمد طلبات
  ولا بيرصد درجات ولا بيدير فصول/شعب ولا بيشوف بيانات الطلاب الأكاديمية. الـ router بيسمحله بـ `/admin/manage*` و`/admin` و`/admin/course/*` بس.
- الشيكات في الداتابيز: الكتالوج `is_admin()` (أدمن أو مسئول نظام)، العمليات اليومية `is_operator()` (أدمن بس)، الحسابات والبيانات
  `is_system_manager()`. رؤية بيانات طالب: `staff_sees_student(uuid)` (الأدمن، أو مرشده، أو منسق برنامجه).
- مفيش كتابة مباشرة على أي جدول من `authenticated` (كله RPC)، إلا `notifications(read_at)` و`profiles(fcm_token)`. والـ `anon` ملوش أي صلاحية على الجداول.
- اللائحة فيها `study_system` (`credit_hours` / `semesters` / `annual`) و`course_count` (عدد مواد الخطة)، بيتحفظوا بـ `sm_set_regulation_profile`،
  والمعالج بيطلبهم في الخطوة الأولى، والفحص بيرفض `course_count_mismatch` لو ورقة الخطة عدد موادها مختلف (migration 32).
- الحساب الأول لمسئول النظام على نسخة جديدة بيتعمل من SQL editor في Supabase (التطبيق مفيهوش تسجيل ذاتي):
  `select * from _create_user('<code>', '<الاسم>', 'system_manager', null, null, null, null, '<كلمة سر>');`
  وبعدين هو بيعمل باقي الحسابات من التطبيق. الحساب التجريبي `90004` بيتعمل من `15_dev_system_manager_account.sql`
  (للتطوير فقط، متشغلوش على نسخة الجامعة).

مسار الطلب: الطالب يضيف مواد (draft) ← `submit_request` ← `pending_assistant` (لو فيه معيدين لبرنامجه) ← المعيد يبعته ← `pending_advisor` ← موافقة المرشد
← `pending_coordinator` ← اعتماد الكنترول (الأدمن) ← `approved`. الرفض في أي مرحلة يرجّع الأماكن.

## الـ RPC functions
| Function | مين يستخدمها | بترجع |
|---|---|---|
| `add_course(p_section)` | طالب | `ok` أو كود رفض |
| `remove_course(p_enrollment)` | طالب | `ok` / `dropped` / `withdrawn` / كود رفض |
| `join_waitlist(p_section)` | طالب | `ok` / `section_not_full` / كود رفض |
| `submit_request(p_note default null, p_assistant default null)` | طالب | `ok` / `no_draft_request` / `empty_request` / `assistant_required` / `assistant_not_found`. الملاحظة (500 حرف) بتتحفظ في `registration_requests.student_note` وبتظهر للمعيد والمرشد والمنسق |
| `my_assistants()` | طالب | المعيدين المتاحين لبرنامجه: `assistant_id, university_code, full_name` (فاضية = الطلب بيروح للمرشد على طول) |
| `assistant_requests()` | معيد | الطلبات اللي اختاروه لها، بنفس شكل `advisor_requests()` |
| `assistant_decide(p_request, p_forward, p_note)` | معيد | `ok` / `not_allowed` / `wrong_status` / `note_required` (الإرجاع محتاج ملاحظة) |
| `change_my_password(p_current, p_new)` | الكل | `ok` / `wrong_password` / `weak_password` (أقل من 6) / `same_password`. من زرار الحساب في الشريط (`AccountBadge`) |
| `advisor_decide(p_request, p_approve, p_note)` | مرشد | `ok` / `not_allowed` / `wrong_status` |
| `allow_graduation_extra(p_request)` | مرشد | `ok` / `not_allowed` |
| `coordinator_decide(p_request, p_approve, p_note)` | منسق/أدمن | `ok` / `not_allowed` / `wrong_status` |
| `my_eligibility(p_section)` | طالب (عرض قبل الإضافة) | `null` = مسموح، أو كود رفض |
| `my_academic_summary()` | طالب | صف: `gpa, earned_credits, level, max_credits, registered_credits` |
| `student_academic_summary(p_student)` | مرشد الطالب / منسق / أدمن | نفس الصف، أو exception `not_allowed` |
| `current_user_role()` | الكل | الدور بتاع المستخدم الحالي |
| `my_offered_sections()` | طالب | صف لكل سكشن متاح من خطته في الترم الحالي (تحت) |
| `my_registration()` | طالب | JSON: `{semester, request, items, total_credits, max_credits}` |
| `admin_prerequisite_map(p_program)` | أدمن / منسق | صف لكل مادة: `course_id, code, title, credits, phase, requirement, prerequisites, unlocks` |
| `admin_prerequisite_candidates(p_course, p_program)` | أدمن | كل المواد ومعاها `allowed` و `reason` لو مينفعش تبقى متطلب للمادة دي |
| `admin_add_prerequisite(p_course, p_prerequisite, p_min_grade, p_program)` | أدمن | `ok` / `not_allowed` / `same_course` / `already_exists` / `not_found` / `invalid_grade` / `cycle_detected` |
| `admin_update_prerequisite_grade(p_course, p_prerequisite, p_min_grade, p_program)` | أدمن | `ok` / `not_allowed` / `invalid_grade` / `not_found` |
| `admin_remove_prerequisite(p_course, p_prerequisite, p_program)` | أدمن | `ok` / `not_allowed` / `not_found` |
| `advisor_requests()` | مرشد | طلبات (غير المسودات) طلابه في الفصل الحالي، بالطالب وملخصه والمواد والمواعيد والساعات من الحد الأقصى. المنتظرة قراره الأول. `not_allowed` (exception) لغير المرشد |
| `advisor_students()` | مرشد | طلابه: `student_id, university_code, full_name, program_name, status, gpa, earned_credits, program_credits, level, request_status, warnings_count` |
| `my_study_plan()` | طالب | صف لكل مادة في برنامجه ومعاها حالته فيها (تحت) |
| `admin_student_plan(p_student)` | أدمن / منسق / مرشد الطالب | نفس الصفوف لطالب معين، أو exception `not_allowed` |
| `admin_list_students()` | أدمن / منسق | `id, university_code, full_name, program, status, gpa, earned_credits, total_credits, level` |
| `admin_set_grade(p_student, p_course, p_semester, p_grade)` | أدمن | `ok` / `not_allowed` / `student_not_found` / `not_in_study_plan` / `semester_not_found` / `invalid_grade` |
| `admin_delete_grade(p_student, p_course, p_semester)` | أدمن | `ok` / `not_allowed` / `not_found` |
| `my_transcript()` | طالب | كشف الدرجات JSON: `student` (بياناته وبرنامجه ولائحته والتحاقه) و`summary` (المعدل والساعات والمستوى) و`semesters[]` (لكل فصل: المواد بتقديرها ونقاطها، المعدل الفصلي والتراكمي بعده، الساعات) |
| `student_transcript(p_student)` | مرشد الطالب / منسق برنامجه / أدمن / مسئول نظام | نفس الشكل، أو exception `not_allowed` / `student_not_found`. الحساب كله في `_transcript` و`_gpa_until` |

### المنسق والأدمن والدكتور (بشعبه)
| Function | مين يستخدمها | بترجع |
|---|---|---|
| `coordinator_requests()` | منسق / أدمن | الطلبات المنتظرة اعتماده + اللي قرر فيها، بنفس شكل `advisor_requests()` + `advisor_name` |
| `staff_overview()` | منسق / أدمن | JSON أرقام الفصل الحالي: الطلبات في كل مرحلة، الطلاب، الشعب (ممتلئة/قريبة)، الانتظار، الإنذارات |
| `staff_sections(p_semester)` | منسق / أدمن | الشعب بسعتها والمحجوز والمعتمد وقائمة الانتظار والمدرس والمواعيد (`null` = الفصل الحالي) |
| `staff_warnings(p_semester)` | منسق / أدمن | الإنذارات الأكاديمية |
| `record_semester_warnings(p_semester)` | أدمن | عدد الإنذارات الجديدة |
| `admin_save_semester(...)` / `admin_delete_semester(p_id)` | أدمن | `ok` / `invalid_semester` / `invalid_dates` / `semester_exists` / `in_use`. فصل واحد بس بيبقى `is_current` |
| `admin_save_section(p_id, p_semester, p_course, p_section_no, p_capacity, p_instructor)` / `admin_delete_section` | أدمن | `ok` / `section_exists` / `instructor_not_found` / `capacity_below_enrolled` / `has_enrollments` |
| `admin_set_section_meetings(p_section, p_meetings)` | أدمن | بيستبدل المواعيد (وفيها `staff` اختياري): `ok` / `invalid_meeting` / `instructor_conflict` / `room_conflict`. المحاضرة المشتركة (نفس المادة واليوم والوقت بالظبط) مش تعارض قاعة ولا مدرس (`_shared_slot`) |
| `admin_edit_meeting(p_section, p_day, p_start, p_course, p_meeting, p_force, p_shared)` | أدمن | تعديل ميعاد واحد من الجدول (migration 45). `p_shared` (migration 49): شعب المجموعات التانية في نفس المحاضرة المشتركة، والتعديل بيتطبق عليهم كلهم مرة واحدة (كله أو ولا حاجة)، والفحص بيتجاهل نسخها فمش بتتعارض مع نفسها، و`not_found` لو شعبة منهم مفيهاش الميعاد ده. التطبيق بيبعتهم لوحده من الجدول (`sharedCopies`: نفس المادة واليوم والوقت والقاعة والنوع) والفورم بيقول "محاضرة مشتركة". الباقي: المادة (`null` = نفسها؛ غيرها = الميعاد بيتنقل لشعبتها في نفس المجموعة أو بتتعمل، والشعبة القديمة لو فضيت ومفيهاش طلاب بتتشال) واليوم والوقت والنوع والقاعة والمحاضر. JSON `{result, applied, warnings, codes}`. بيمنع: `meeting_overlap` / `room_conflict` / `instructor_conflict` (و`codes` = المواد اللي واخداها) / `invalid_meeting` / `course_not_found`. بيحذّر (الحفظ بـ `p_force` بس): `group_conflict` / `staff_busy` / `students_clash` / `source_has_students` |
| `admin_course_equivalents()` / `admin_equivalence_suggestions()` | أدمن | معادلة المواد (migration 46): المربوطة (`course_id, code, title, regulations, taught_with, with_code, with_title, with_regulations, linked_sections`)، والاقتراحات بنفس الشكل + `score` (تشابه الاسم ≥ 0.45 مع مادة ليها شعب في الفصل الحالي من لائحة تانية) |
| `admin_set_course_equivalent(p_course, p_taught_with)` | أدمن | `ok` / `not_allowed` / `not_found` / `same_course` / `chained`. `null` بيفك الربط |
| `admin_import_timetable(p_semester, p_rows, p_dry_run, p_skip_unknown)` | أدمن | رفع جدول المحاضرات والسكاشن (migration 42)، فحص ثم تطبيق كله أو ولا حاجة. JSON زي باقي الاستيرادات + `notes` (ملاحظات مبتمنعش) و`sections` (`new_sections` / `updated_sections` / `meetings` / `skipped_rows`). تحت |
| `admin_export_registrations(p_semester)` | الكنترول بس (`is_operator`) | التسجيل المعتمد نهائيًا لسيرفر الجامعة (migration 50): صف لكل مادة `enrolled` أو `withdrawn` في طلب `approved`: `student_code, student_name, program_code, regulation_code, academic_year, term (1/2/3), course_code, course_title, credits, section_no, group_name, is_improvement, status, advisor_code, approved_by, approved_at`. exception `not_allowed` لغيره (الـ IT كمان). في التطبيق زرار ⬇ جنب البحث في شاشة الاعتماد: Excel أو CSV بأعمدة Oracle (`STUDENT_CODE`, `COURSE_CODE`، ...، `registration_export.dart`)، والفصل الحالي بس |
| `instructor_sections()` | مرشد (الدكتور) | شعبه في الفصل الحالي |
| `instructor_roster(p_section)` | مرشد (الدكتور) | الطلاب المعتمدين في شعبته ودرجاتهم. exception `not_allowed` لو الشعبة مش بتاعته |
| `instructor_set_grade(p_section, p_student, p_grade)` | مرشد (الدكتور) | `ok` / `not_allowed` / `not_found` / `invalid_grade`. `null` بيمسح الدرجة، و `W` محجوزة للنظام |

الشاشات: الأدمن/الكنترول (`/admin`): نظرة عامة، الاعتماد، الطلاب، الشعب، الإنذارات، الفصول والشعب
ومواعيدها + المتطلبات والدرجات. المرشد (`/advisor`): الطلبات بملاحظاتها، طلابه، وشعبه (`/advisor/sections`) وكشف طلابها لرصد الدرجات، وجدوله (`/advisor/schedule`).
**رفع جدول الكلية (Excel)** (migration 42): في شاشة الشعب عند الأدمن زرار "رفع جدول (Excel)" على الفصل المختار (`timetableSpec` في `import_file.dart`،
و`timetableImportJob` في `sections_admin_screen.dart`). صف لكل ميعاد: `group, course, kind, day, start, end, room, staff` واختياري `program, section, capacity`
(الأعمدة بالعربي كمان، والوقت ممكن يبقى عمود واحد `09:00 - 10:30`، واليوم والنوع بالعربي أو الإنجليزي). كل مجموعة = شعبة للمادة (`sections.group_name`)،
ومواعيدها بتتبدل باللي في الملف، واسم المحاضر بيتحفظ نص في `section_meetings.staff` (ولو طابق اسم مرشد واحد بالظبط بيبقى مدرس الشعبة).
المادة بالكود، أو بالاسم جوه خطة `program` (أكتر من مادة بنفس الاسم = `ambiguous_course`)، أو بأقرب اسم (pg_trgm ≥ 0.55 وكل كلمة ليها شبيه في الاسم) وده
ملاحظة `course_guessed`. الأخطاء: `course_not_found` / `ambiguous_course` / `program_not_found` / `invalid_day` / `invalid_time` / `invalid_meeting` /
`group_missing` / `room_conflict` / `capacity_below_enrolled`، والملاحظات: `course_guessed` / `group_conflict` (مادتين لنفس المجموعة في نفس الوقت) / `skipped_unknown`.
"تخطي المواد اللي مش في النظام" (`p_skip_unknown`) بيتخطى المادة أو البرنامج المجهول بدل ما يرفض (لبرامج خطتها لسه مترفعتش).
عمود `program` بيقبل أكتر من برنامج (`COMM22, CONTROL22, BIO22`، migration 44): المادة بتتدور في خطط البرامج دي كلها، والمجهول منهم بيتجاهل لو فيه واحد معروف.
جدول قسم الكهرباء خريف 2026 من PDF الكلية (aSc Timetables، 21 مجموعة، 308 ميعاد) في `docs/timetables/electrical_fall_2026.xlsx` بأسماء المواد زي ما هي
والبرنامج: مجموعات `Electrical Phase N-A/B` (السنة التانية والتالتة) مشتركة بين الاتصالات والتحكم والبايو فبرنامجها `COMM22, CONTROL22, BIO22`،
و`Communication/Control/Bio-Electronics Phase C/D` لبرنامجها بس. الجدول ده للترم الأول من السنة التانية للخامسة، وجداول الإعدادي لسه جاية. صفوف البايو والاختياري بتتخطى لحد ما خططها تترفع.

**جدول موحد للوائح** (migration 46): طلاب اللائحة القديمة بيحضروا مع طلاب الجديدة. `course_equivalents` (المادة ← `taught_with` المادة اللي ليها الشعب)،
زرار "معادلة المواد" في شاشة الشعب عند الأدمن (`course_equivalents_dialog.dart`: المربوطة، اقتراحات بالاسم بتتأكد واحد واحد، ربط يدوي).
لكل شعبة أصل بتتعمل شعبة مربوطة للمادة التابعة (`sections.linked_to`) في نفس المجموعة، ومواعيدها ومدرسها ومجموعتها بتتنسخ وتتحدث لوحدها
(triggers على `section_meetings` و`sections` بتنادي `_sync_linked_sections`). الطالب بيسجل في شعبة مادته وسعتها لوحدها. المربوطة مبتتعدلش لوحدها
(`linked_section`)، ومش بتتحسب في تعارض القاعة والمدرس والمجموعة، و`_shared_slot` بيعتبر المادتين المربوطتين نفس المحاضرة. فك الربط بيشيل الشعب المربوطة
اللي مفيهاش طلاب. `staff_sections` فيها `linked_to` و`linked_codes`، والجدول بيعرض الأصل بس وتحته "ومعاها: …".

**الأقسام** (migration 48): `departments(code, name_ar, name_en)` و`programs.department_id` (القسم = التخصص الرئيسي، والبرنامج = الفرعي؛ ELEC = الكهرباء لكل البرامج الحالية).
`my_scope()` بيرجع مع كل برنامج `department_id/code/name`. الإدارة من فورم البرنامج (قائمة القسم + زرار إدارة الأقسام) ومن شاشة الشعب (`departments_dialog.dart`).
الأقسام مش جزء من نسخة التصدير/الاستيراد لسه.
**شاشة الشعب عند الأدمن** (`sections_admin_screen.dart` + `coordination/presentation/widgets/sections_scope.dart`): الفصل وزرار قائمة/جدول والإجراءات
(على الموبايل في قائمة ⋮)، وتحتهم الاختيار بالترتيب: القسم ← البرنامج ← السنة ← الترم (`sectionsSelectionProvider`؛ قسم أو برنامج واحد بيتختار لوحده).
ديسكتوب: صفوف chips، موبايل: شريط صغير بيفتح bottom sheet. القائمة والجدول بيتبعوا نفس الاختيار، والقائمة مع برنامج بتتقسم بعناوين السنة والترم.
**الجدول الأسبوعي** (محاضرات / تمارين / معامل): في شاشة الشعب عند الأدمن زرار "قائمة / الجدول الأسبوعي"
(`SectionsOrTimetable` و`ProgramTimetableView` في `coordination/presentation/widgets/program_timetable_view.dart`). بشكل جداول الكلية (PDF):
الأيام صفوف والفترات أعمدة، وفي الخانة النوع والقاعة والمادة والمحاضر (`PeriodTimetable` في `core/widgets/period_timetable.dart`، والفترات بتتحسب من المواعيد نفسها
بـ `timetablePeriods`، والمعمل الطويل بياخد فتراته). نفس الـ widget لجدول الدكتور (`/advisor/schedule`). العرض "حسب المجموعة" (الافتراضي لو الشعب جاية من رفع جدول):
مجموعة واحدة زي صفحة الـ PDF (`groupTimetable`، التداخل بين موادها بالأحمر). و"حسب البرنامج": بيختار برنامج وسنة وترم،
وبيربط الشعب (`staff_sections`) بمكان المادة في الخطة (`admin_prerequisite_map(p_program)`) على الجهاز من غير migration.
`buildTimetable` بيعلّم التعارض: ميعادين متداخلين لمادتين مختلفتين في نفس السنة والترم **وفي نفس المجموعة** (شعبتين لنفس المادة عادي، ومجموعتين مختلفتين مش تعارض لأن كل مجموعة بتحضر مواعيدها).
المحاضرة المشتركة (الدكتور بيدي محاضرة واحدة لـ 1-D و2-D و3-D، وهي في الجدول ميعاد متكرر في شعبة كل مجموعة) بتتجمع في خانة واحدة في عرض البرنامج (`sharedMeetings` و`groupsLabel`: "Communication Phase 1-D، 2-D، 3-D"). الضغط على ميعاد
عند الأدمن بيفتح تعديل الميعاد ده (`showMeetingEditDialog` في `admin/presentation/widgets/meeting_edit_dialog.dart`: التحذيرات بتظهر و"احفظ برضه"،
وأي تغيير بعدها بيتفحص تاني، و"تعديل الشعبة كلها" بيفتح فورم الشعبة)، ديسكتوب: الجدول كامل (السبت للخميس)، موبايل: الأيام tabs.

**ملاحظات الطلب** (`notes` في `advisor_requests()` و`coordinator_requests()`، من `_request_notes` الداخلية، ومعاها `student_note`):
مصفوفة `{kind, a, b, codes}`: `over_limit` (a ساعات، b الحد) · `below_min` · `improvement` / `retake` (codes) ·
`failed_not_registered` (راسب في مواد متاحة ومش في الطلب) · `skipped_compulsory` (إجباري من ترم أقدم متاح ومتطلباته مستوفاة ومش في الطلب) ·
`low_gpa` (a المعدل، b حد الإنذار) · `warnings` (a العدد) · `may_graduate` (a المنجز + المطلوب، b ساعات البرنامج).
النص في التطبيق من `requestNoteText` و`RequestNotesCard` (`registration/presentation/widgets/review_request_parts.dart`).
التبويبات أكتر من 5 على الموبايل بتتجمع في "المزيد" (`AdaptiveScaffold`).

### الإشعارات
- جدول `notifications` بتكتب فيه الداتابيز بـ `notify()` (قرار المرشد والمنسق، تقديم الطلب، الدرجات، ترقية قائمة الانتظار). المستخدم بيقرا إشعاراته بس ويعدّل `read_at` بس (صلاحية على العمود).
- التطبيق بيعرضها من جرس في شريط العنوان لكل الأدوار، وبيتحدث لحظيًا من Supabase Realtime (والجدول في `supabase_realtime`)، وكل دقيقة كاحتياطي. الـ Push على الموبايل (FCM) لسه.

### مسئول النظام (`sm_*`، كلها `not_allowed` لغيره)
| Function | بترجع |
|---|---|
| `sm_list_users()` | كل الحسابات: `id, university_code, full_name, role, phone, status, program_id, program_code, advisor_id, advisor_name, admission_semester, record_count` |
| `sm_create_user(p_code, p_name, p_role, p_program, p_advisor, p_phone, p_password)` | صف: `result, created_id, initial_password` (كلمة السر العشوائية بتظهر مرة واحدة). الأكواد: `ok` / `invalid_code` / `invalid_name` / `weak_password` / `program_required` / `program_not_found` / `advisor_not_found` / `code_exists` |
| `sm_import_users(p_rows, p_dry_run)` | JSON: `{result, applied, dry_run, total, failed, rows:[{row, code, name, result, password}]}` |
| `sm_update_user(p_user, p_name, p_phone, p_program, p_advisor, p_clear_advisor, p_status)` | `ok` / `user_not_found` / `invalid_status` / `not_a_student` / `has_records` (مينفعش يتغير برنامج طالب عنده درجات) / ... |
| `sm_reset_password(p_user, p_password)` | صف: `result, initial_password` |
| `sm_reveal_password(p_user)` | صف: `result, password, updated_at, source`. `no_copy` للحسابات اللي اتعملت قبل migration 41 ومتغيرتش. كل عرض بيتسجل في `private.password_reveals` |
| `sm_user_delete_impact(p_user)` | JSON: `result` (`ok` / `cannot_delete_self` / `last_system_manager`) + الأعداد: `grades, enrollments, requests, warnings, advisees, sections, reviewed, pending_review` |
| `sm_delete_user(p_user, p_confirm)` | حذف نهائي، و`p_confirm` لازم يساوي كود الحساب (`confirm_mismatch`). الطالب: أماكنه بترجع للشعب وبياناته بتتمسح. الموظف: طلابه وشعبه بيبقوا من غيره، والطلبات اللي عند المعيد بتروح للمرشد. بيتسجل في `account_deletions` (migration 40) |
| `sm_save_regulation(..., p_max_low, p_low_threshold, p_max_summer_low)` / `sm_delete_regulation` | لائحة + حدود الساعات (`max_credits_default` 18، `max_credits_high` 21، `high_gpa_threshold` 3.0، `max_credits_summer` 9). اختياري (لائحة 2022): `max_credits_low` 14 لمعدل أقل من `low_gpa_threshold` (2.0)، و`max_credits_summer_low` 8 صيفًا لمعدل أقل من الحد العالي؛ فاضيين = الحدود العادية. اللائحة الجديدة بتبدأ **مسودة** |
| `sm_set_regulation_published(p_id, p_published)` | `ok` / `not_found` / `empty_plan` (النشر محتاج برنامج له خطة). اللائحة غير المنشورة: طلابها مبيشوفوش خطة ولا مواد متاحة، والإضافة بترفض `regulation_not_published` |
| `sm_create_regulation_package(p_regulation, p_program, p_rows, p_dry_run)` | معالج اللائحة: لائحة + برنامج + ورقة الخطة (مواد، مجموعات اختيارية، مكان كل مادة، متطلبات) في transaction واحدة. نفس شكل `sm_import_rows` + `plan_credits`/`program_credits`. أكواد زيادة: `course_differs` (كود موجود باسم أو ساعات مختلفة) و`credits_mismatch` (مجموع الخطة ≠ ساعات البرنامج) |
| `sm_add_program_package(p_regulation, p_program, p_rows, p_dry_run)` | برنامج + ورقة خطته تحت **لائحة موجودة** (اللائحة بتضم أكتر من برنامج، وكل ورقة لبرنامج واحد). نفس الفحص والأكواد، من غير إنشاء لائحة ولا `course_count`. `not_found` لو اللائحة مش موجودة (migration 35) |
| `sm_advisor_loads()` | المرشدين: `advisor_id, university_code, full_name, students, capacity, programs` |
| `sm_set_advisor_capacity(p_user, p_capacity)` | `ok` / `user_not_found` / `not_an_advisor` / `invalid_value` / `capacity_below_assigned` (`null` = من غير حد) |
| `sm_distribute_advisees(p_program, p_dry_run)` | JSON `{result, dry_run, assigned, remaining, rows:[{code, name, advisor_code, advisor_name}]}`: الطلاب اللي من غير مرشد للمرشدين اللي ليهم حد وعندهم مكان، الأولوية للي معاه طلاب من نفس البرنامج ثم الأقل نسبة |
| `sm_assign_advisees(p_advisor, p_codes, p_dry_run)` | لستة طلاب بأكوادهم لدكتور (`p_advisor = null` بيشيل مرشدهم)، كله أو ولا حاجة. JSON `{result, assigned, moved, already, unknown, not_students, load, capacity}`، و`result`: `ok` / `empty` / `not_an_advisor` / `unknown_codes` / `advisor_full` (migration 38) |
| `sm_set_staff_programs(p_user, p_programs)` | برامج المعيد (فاضية = كل البرامج): `ok` / `not_an_assistant` / `program_not_found` / `user_not_found` |
| `sm_save_department(p_id, p_code, p_name_ar, p_name_en)` / `sm_delete_department(p_id)` | الأقسام (migration 48، `is_admin()`): صف `result, saved_id`: `ok` / `invalid_code` / `invalid_name` / `code_exists` / `not_found` |
| `sm_set_program_department(p_program, p_department)` | قسم البرنامج (`null` = من غير قسم): `ok` / `department_not_found` / `not_found` |
| `sm_save_program` / `sm_delete_program` / `sm_duplicate_program` | برنامج تابع للائحة؛ النسخ بيعمل نسخة بخطتها ومجموعاتها |
| `sm_save_course` / `sm_delete_course` | مادة (مشتركة بين البرامج)؛ مبتتحذفش لو عليها سكاشن أو درجات (`in_use`) |
| `sm_save_elective_group` / `sm_delete_elective_group` | مجموعات اختيارية لبرنامج |
| `sm_set_plan_course(p_program, p_course, p_phase, p_requirement, p_group, p_year, p_term)` / `sm_remove_plan_course` | مكان المادة في خطة البرنامج |
| `sm_export_data(p_sections)` | JSON: `catalog` (لوائح، برامج، مجموعات، مواد، خطط، متطلبات، فصول) و `users` و `grades`، بالأكواد |
| `sm_import_package(p_payload, p_dry_run)` | استيراد نسخة كاملة في transaction واحدة، بالأكواد (إضافة أو تحديث) |
| `sm_import_rows(p_kind, p_rows, p_dry_run)` | استيراد CSV من نوع: `regulations` `programs` `elective_groups` `courses` `plan` `prerequisites` `semesters` `users` `grades` |

- **الاستيراد من Excel:** شاشات الاستيراد (والمعالج) بتقبل `.xlsx` و`.csv`. القراءة والكتابة في `core/files/xlsx.dart` (من غير مكتبة، zip + XML)
  و`readSheets` في `core/files/spreadsheet.dart`. لو فيه أكتر من ورقة بيختار اللي أعمدتها مناسبة، ولو الأعمدة مش معروفة بتظهر مطابقة الأعمدة
  (`SheetSelection` / `SheetOptions` في `manager/presentation/widgets/sheet_mapping.dart`). أسماء الأعمدة المقبولة (إنجليزي وعربي وأسماء Oracle
  الشائعة زي `STUDENT_CODE`) في `aliases` بتاعة كل `ImportSpec`، والسنة `2024-2025` والترم `1/2/3` بيتحولوا تلقائيًا. النماذج بتتحمل `.xlsx`.
  نقل بيانات الجامعة من Oracle: `docs/oracle_migration_guide.pdf` (استعلامات جاهزة وخطوات التصدير من SQL Developer).
- كل الاستيرادات: فحص (`p_dry_run = true`) ثم تطبيق، وأي صف فيه مشكلة = ولا حاجة بتتضاف وبيرجع رقمه وسببه.
- كلمات السر مبتتصدّرش. الحسابات الجديدة بتتعمل بكلمة سر عشوائية، والموجودة بتتسيب زي ما هي.
- **نسخة كلمة السر** (migration 41، طلب الكلية): أي إنشاء أو إعادة تعيين أو تغيير بيحفظ نسخة مشفرة (`pgp_sym_encrypt`) في
  `private.password_copies`، والمفتاح في Supabase Vault (`password_copy_key`، بيتعمل لوحده أول مرة). الـ schema `private` مفيش لأي دور
  من أدوار الـ API صلاحية عليها، ومسئول النظام بس بيعرضها (`sm_reveal_password`، زرار "عرض كلمة السر" في فورم الحساب بعد تنبيه).
  عند النقل لسيرفر الجامعة لازم الـ Vault يتنقل بمفتاحه، وإلا النسخ القديمة متتفكش (الحل: إعادة تعيين).
- **حذف حساب** (طالب أو موظف): من قائمة ⋮ جنب الحساب في شاشة الحسابات، أو زرار "حذف الحساب" في فورم الحساب، وبيعرض ⚠️ اللي هيتمسح (`sm_user_delete_impact`) ومبيتفعلش غير لما يتكتب كود الحساب.
- الشعب والمواعيد وطلبات التسجيل الحالية **مبتتنقلش** في النسخة الكاملة.
- **اللوائح المتعددة:** كل برنامج تابع للائحة (2007: `COMM` 171 ساعة، 2022: `COMM22` 160 ساعة بمواد وأكواد مختلفة).
  مسئول النظام بيضيف لائحة كاملة من شاشة اللوائح بزرار "لائحة جديدة بخطتها" (شيت Excel أو CSV بصيغة `templates/regulation_2022_plan.csv`،
  فحص ثم إنشاء)، واللائحة بتبقى مسودة لحد ما ينشرها. المادة المشتركة بين لائحتين بنفس الكود لازم تتطابق في الاسم والساعات.
  مادة ليها `min_earned_credits` (مشروع التخرج 1 = 115 ساعة) بترفض بـ `min_credits_not_met` لو الطالب منجزش العدد ده.
- **نطاق الأدوار:** الطالب تابع لبرنامجه ولائحته، المرشد لطلابه ولشعبه اللي بيدرّسها، والمعيد للبرامج اللي مسئول النظام يعيّنها له
  (`staff_programs`؛ من غير تعيين بيشوف الكل). الأدمن ومسئول النظام بيشوفوا كل شيء. `my_scope()` بترجع البرامج واللوائح لأي حساب،
  و`my_regulation()` لبرنامج الطالب وهل لائحته منشورة. دوال المنسق (`coordinator_requests` و`staff_*` و`admin_list_students`
  و`coordinator_decide`) بتفلتر بـ `staff_sees_program` / `staff_sees_course` الداخليتين.
- حدود الساعات لكل لائحة: 2007 → 21/18/9. 2022 → 21 لمعدل ≥ 3.0، و18 لـ 2.0–3.0، و14 لأقل من 2.0، وصيفًا 9 أو 8 لمعدل أقل من 3.0.
- قواعد أكاديمية جزء من اللائحة (migration 28): `warning_gpa_threshold` (حد الإنذار، الافتراضي 2.0، بيستخدمه
  `record_semester_warnings`) و`level_thresholds` (نسب المستويات، الافتراضي 20/40/60/80، بيستخدمها `student_level`).
  في `sm_save_regulation` الـ parameters دول اختيارية، و`null` يسيبهم زي ما هما.
- قواعد التقديرات لكل لائحة (migration 29): `grade_letters` (التقديرات المسموحة، null = الكل؛ 2007 من غير A+ و IP)،
  و`retake_max_grade` (أقصى تقدير للإعادة بعد الرسوب، 2022 = B+) و`max_improvements` (2022 = 5). رصد الدرجة بيرفض
  `grade_not_in_regulation` / `retake_grade_capped`، والتسجيل بيرفض `improvement_limit_reached`. بتتحفظ بـ `sm_set_regulation_grading`،
  وشرط ساعات المادة بـ `sm_set_course_min_credits`. جدول التقديرات فيه A+ و IP (لائحة 2022).
- رصد فصل كامل لطالب (migration 30): `admin_set_semester_grades(p_student, p_semester, p_grades)`، كل الصفوف أو ولا صف.
- الحسابات بأسماء الأدوار (`31_role_accounts_and_first_students.sql`): sysmanager / admin / coordinator (بقى أدمن من migration 47) / advisor / instructor (بقى مرشد من migration 37؛ الحسابين دول اتشالوا بعد كده والدكاترة دلوقتي حسابات بأكوادهم)،
  والطالبين 103052 و100640. سكربت بيتشغل مرة واحدة بـ SQL (مش migration)، واتشغل على المشروع 2026-12-03. الأكواد وكلمات السر
  في `accounts.local.md` (محلي، في `.gitignore`)؛ ممنوع تتكتب في أي ملف متضاف للـ git.
- الترم الحالي (id 1، خريف 2026/2027): الإضافة مفتوحة لحد 2026-12-20 (`add_deadline`) للتجربة. الشعب التجريبية اتشالت (`43_clear_demo_timetable.sql`، 2026-12-04)، والشعب بتيجي من رفع جداول الكلية بس.
- لسه ثابت ومش قابل للتعديل من لائحة لأخرى: نسب جدول التقديرات (المئوية) ومراحل الخطة الثلاثة (`preparatory` / `basic` / `specialized`).
- إنشاء الحسابات بيتم جوه الداتابيز (`_create_user` بتكتب في `auth.users`)، من غير `service_role` في التطبيق.

### الخطة الدراسية والدرجات
- `program_courses.plan_year` (0 = إعدادي، 1..4 = Phase A..D) و `plan_term` (1 / 2) من استمارة الإرشاد.
  المواد اللي مش في الاستمارة (التدريب الصيفي، CHM 112، LNG 117، ELTE 221/317/318/319) قيمتهم `null`.
  `my_offered_sections()` و `admin_prerequisite_map()` بيرجعوا `plan_year` و `plan_term` كمان.
- صف الخطة: `course_id, code, title, credits, kind, phase, requirement, elective_group, plan_year, plan_term,
  grade, status, prereqs_met, offered, prerequisites, attempts`
  - `status`: `passed` / `registered` / `failed` / `remaining`
  - `prerequisites`: `[{code, title, min_grade, passed}]`، و `attempts`: `[{semester_id, academic_year, term, grade}]`
- الأدمن هو اللي بيدخل الدرجات (تقدير حرفي من `grade_scale`) على فصل معين. الدرجة بتتسجل في `course_attempts`،
  والمعدل والساعات والمتطلبات بيتحسبوا منها تلقائيًا. فيه فصول سابقة (2022/2023 → 2025/2026) لدرجات السنين اللي فاتت.
- جدول الخطة في الواجهة widget واحد: `core/widgets/study_plan_grid.dart` (عمود لكل سنة، وتحته الترم الأول ثم التاني).
- شجرة المواد: `core/widgets/prerequisite_tree.dart` (`PrerequisiteTree` + `TreeCourse`): عمود لكل ترم جوه شريط السنة، وخطوط منحنية
  من المتطلب للمادة اللي بيفتحها. الضغط على مادة بيعلّم سلسلتها (اللي قبلها بالأزرق واللي بعدها بالبرتقالي) ويفتح كارت فيه القفز للمتطلبات
  والمواد اللي بتفتحها. فيها بحث، "المرتبطة بس"، تكبير/تصغير/ملء الشاشة، وبتتعكس في RTL. خطة الطالب (وخطة الطالب عند المرشد والمنسق)
  بتتعرض بـ `PlanCoursesView` (`courses/presentation/widgets/plan_courses_view.dart`) بمفتاح شجرة/جدول، والشجرة الافتراضي.
  شاشة المواد عند الأدمن فيها قائمة/شجرة، والشجرة لبرنامج تختاره (`admin_prerequisite_map(p_program)`) و"إدارة المتطلبات" بتفتح جنبها على الديسكتوب.
- معالج "لائحة جديدة بخطتها" خطوات (`new_regulation_wizard.dart`): **ورقة الخطة الأول** ← اللائحة ← حدود الساعات ← البرنامج ← المراجعة والإنشاء.
  ونفس المعالج لبرنامج تاني تحت لائحة موجودة (`showAddProgramWizard`، زرار "برنامج جديد بخطته" في كارت كل لائحة): الورقة ← البرنامج ← المراجعة،
  وبينادي `sm_add_program_package`. المواد الموجودة بنفس الكود بتتعاد استخدامها.
  أول ما الورقة تترفع بتتراجع على الجهاز (`manager/data/plan_sheet_review.dart`): أخطاء بتمنع تكمل (كود متكرر، مجموعة مش متعرّفة، متطلب دائري،
  مجموعة موادها أقل من المطلوب، سنة/ترم/ساعات غلط) وملاحظات (متطلب برا الورقة، متطلب في نفس الترم أو بعده، كود مؤقت زي `TRN X11`، مجموعة فاضية)،
  وبتملى عدد المواد وساعات التخرج (من غير التدريب) والسنة وكود اللائحة من اسم الملف. ورق جاهز في `docs/regulations/` للائحتين 2007 و2022: اتصالات (برنامج اللائحة) وتحكم وإلكترونيات حيوية (بتترفع بـ "برنامج جديد بخطته")، من PDF اللوايح.
  عمود `phase` اختياري في الورقة (migration 34)، والتدريب والمواد صفر الساعات مش جزء من مقارنة `credits_mismatch`.
  وكل خطوة بتتأكد من حقولها قبل اللي بعدها، والمراجعة فيها "تعديل" لكل جزء، والفحص ثم الإنشاء في الآخر.

المتطلب الدائري ممنوع جوه الداتابيز (trigger)، حتى لو حد عدّل الجدول مباشرة.
**المتطلبات تبع البرنامج** (migration 36): اللائحة مجرد إطار، والبيانات في برامجها، ونفس المادة ممكن متطلباتها تختلف من برنامج للتاني.
`course_prerequisites.program_id` (null = مشترك لكل البرامج)، والأهلية والخطة بيقروا متطلبات برنامج الطالب + المشتركة، والدائرة بتتحسب جوه البرنامج.
ورقة البرنامج بتكتب متطلباتها لبرنامجها بس، ونسخ برنامج بينسخ متطلباته، واستيراد المتطلبات فيه عمود `program` اختياري.
في شاشة المواد عند الأدمن اختيار البرنامج فوق القائمة، والتعديل بيتم على متطلبات البرنامج المعروض (`program_id` في `admin_prerequisite_map`).
`prerequisites` في الخريطة: `[{course_id, code, title, min_grade}]`، و `unlocks`: `[{course_id, code, title}]`.
| `record_semester_warnings(p_semester)` | أدمن | عدد الإنذارات الجديدة |

الـ functions اللي بتاخد `p_student` زي `student_gpa` و `check_eligibility` داخلية بس، والتطبيق ممنوع يناديها.
ومفيش أي function تتنادي من غير تسجيل دخول.

### أعمدة `my_offered_sections()`
`section_id, course_id, code, title, credits, kind, phase, requirement, elective_group, section_no,
capacity, enrolled_count, already_passed, my_status, on_waitlist, eligibility, meetings, prerequisites, plan_year, plan_term,
group_name, conflicts_with`
- `eligibility`: `null` = يقدر يسجل. غير كده كود السبب (`already_registered` لو مسجلها بالفعل)
- `already_passed = true` → التسجيل هيبقى تحسين، اعرض badge "تحسين"
- `meetings`: `[{day: 0-6 (0 = الأحد), start: "09:00", end: "10:40", kind, room, staff}]`
- `conflicts_with`: أكواد المواد اللي في طلب الطالب (requested / enrolled) ومواعيدها متداخلة مع الشعبة دي. الكارت بيعرض "بتتعارض مع مواعيد X اللي في طلبك"
  حتى لو فيه سبب رفض تاني، والتفاصيل بتقول "مفيش تعارض" لو فاضية (`OfferedSection.hasConflict`)
- `prerequisites`: `[{code, title, passed}]`
- `my_status`: `requested` (في السلة) / `enrolled` (معتمد) / `null`

### `my_registration()`
- `request.status`: `draft` / `pending_advisor` / `pending_coordinator` / `approved` / `rejected`، أو `request = null` لو مفيش طلب
- `items[]`: `enrollment_id, status, is_improvement, section_id, section_no, code, title, credits, meetings`
- `semester`: كل المواعيد (`registration_opens`, `add_deadline`, `drop_deadline`, `withdraw_deadline`, ...)

بعد أي `add_course` أو `remove_course` أو `submit_request`، اعمل refresh للاتنين.

## الهوية البصرية ("دفتر")
- كل الهوية في `core/theme/brand.dart` و`core/theme/app_theme.dart`. ممنوع لون أو `BorderRadius` أو ظل مكتوب في الشاشات:
  الألوان من `context.brand` (`BrandPalette`: حبر ink، ورق paper، ختم seal برتقالي MTI) أو `colorScheme`، والأشكال من
  `Brand.shape()` / `Brand.panel()` / `Brand.tint()` (زاويتين مقصوصتين بس: أول البداية وآخر النهاية)، والأرقام والأكواد بـ `Brand.numeric()` / `Brand.code()` (IBM Plex Mono).
- مفيش ظلال؛ حدود رفيعة (`hairline`). الحقول بخط تحت. الشريط الجانبي على الديسكتوب حبر غامق عليه نقشة الخاتم (`KhatamPattern`) وحافة بلون الختم، والعلامة `BrandMark` = حروف MTI من لوجو الجامعة (`assets/images/mti-mark.png`، مقصوصة من `mti-logo-light-roboto.png`) على لوح ورق بزوايا مقصوصة، و`BrandMark.full` اللوجو كامل في شاشة الدخول.
- الخط: `IBM Plex Sans Arabic` للعربي والإنجليزي، و`IBM Plex Mono` للأرقام والأكواد
- Light و Dark mode الاتنين
- ألوان الحالات ثابتة في كل التطبيق:
  متاحة = أخضر · في السلة = أزرق · معتمدة = أخضر غامق · مقفولة (متطلبات) = رمادي بقفل
  تعارض/ممتلئة = برتقالي · مرفوض = أحمر · قيد المراجعة = كهرماني
- كل شاشة ليها loading (skeleton) و empty state و error state فيه زرار "إعادة المحاولة"
- **أيقونة التطبيق:** `node tool/app_icon.js` بيعمل الأيقونات كلها (أندرويد mipmap، iOS AppIcon، ويندوز `app_icon.ico`، و`assets/images/app-icon.png` 1024) من `mti-mark.png`. الاسم تحت الأيقونة "تسجيل MTI"، وعنوان نافذة ويندوز "MTI Course Registration".
- **صور الشاشات** (للعرض والمراجعة) من التطبيق نفسه ببيانات الاختبار: `flutter test test/screenshots_test.dart --dart-define=SCREENSHOTS=true` → `build/screenshots/`. من غير الـ define الاختبار بيتخطى.
- **الطالب على الموبايل:** الرئيسية بتبدأ بحالة التسجيل وبعدها الأرقام (المعدل والمستوى جنب بعض)، وفي تفاصيل المادة زرار الإضافة ثابت تحت (`section-actions-bar`).
- **البناء:** `flutter build windows --release --dart-define-from-file=dev.json` و`flutter build apk --release --dart-define-from-file=dev.json` (الـ APK لسه بتوقيع debug لحد ما يتعمل keystore للنشر).
- كود المادة دايمًا بخط monospace صغير فوق اسمها

**أكواد الرفض** (محتاجة رسائل عربي في التطبيق):
`registration_closed`, `student_not_active`, `not_in_study_plan`, `already_registered`,
`prerequisites_not_met`, `project_not_in_summer`, `credit_limit_exceeded`, `time_conflict`,
`section_full`, `section_not_found`, `below_min_credits`, `withdraw_deadline_passed`

## قواعد اللائحة المطبقة
- الحد الأقصى: 21 ساعة لمعدل ≥ 3.0، و 18 لأقل، و 9 في الصيف، ومادة إضافية للتخرج بموافقة المرشد
- المتطلب السابق لازم ينجح فيه بـ D على الأقل
- التحسين مسموح: الأعلى هو اللي يتحسب. الرسوب ثم الإعادة: تقدير الإعادة هو اللي يتحسب
- مشروع التخرج ممنوع في الصيف
- المقعد بيتحجز لحظة الإضافة للسلة، ويتفك لو الطلب اترفض
- قائمة الانتظار: أول طالب مؤهل بيتسجل تلقائيًا لما مكان يفضى
- الإنذار الأكاديمي: معدل فصلي < 2.0 في فصل رئيسي

## هيكل المشروع
```
lib/
├── core/            # router, theme, supabase client, l10n (اللغة والترجمة), error messages
├── features/
│   ├── auth/        # login, role redirect
│   ├── courses/     # available courses, course details
│   ├── registration/# cart, request status, schedule
│   ├── advising/    # المرشد: طلبات التسجيل (موافقة/رفض بملاحظة، مادة إضافية للتخرج) وطلابه وخططهم
│   ├── coordination/# الكنترول (الأدمن): الاعتماد النهائي، نظرة عامة، الشعب والسعة، الإنذارات
│   ├── admin/       # المتطلبات السابقة + درجات الطلاب (للأدمن ومسئول النظام)
│   ├── manager/     # مسئول النظام: الحسابات، اللوائح والخطط، نقل البيانات
│   ├── notifications/ # جرس الإشعارات في كل الشاشات: القايمة، تعليم كمقروء، تحديث لحظي (Realtime)
│   ├── transcript/  # كشف الدرجات: الشاشة، والـ PDF (عربي RTL / إنجليزي) للطباعة والحفظ
│   └── teaching/    # شعب الدكتور (جوه حساب المرشد): كشف الطلاب ورصد الدرجات، الجدول
├── l10n/            # app_ar.arb (القالب) / app_en.arb + gen/ (الكود المتولّد)
└── main.dart
supabase/            # ملفات SQL بالترتيب 01 → 50 (كلها متطبقة؛ 31 و43 سكربتات بتتشغل مرة واحدة مش migrations)، وأي تعديل جديد يبقى 51 وهكذا
  tests/             # e2e_registration_flow.sql: لائحة جديدة ← طالب ← موافقة نهائية ← درجة، وكل خطوة بتشيك صلاحيات الأدوار (بيعمل rollback)
  templates/         # regulation_2022_plan.csv: ورقة خطة لائحة 2022 (نموذج لمعالج اللائحة)
```
كل feature جواه: `data/` (repositories) و `providers/` و `presentation/` (screens + widgets).

## خطة البناء
1. إنشاء المشروع + ربط Supabase + Login + توجيه حسب الدور
2. الطالب: المواد المتاحة + تفاصيل المادة + السلة
3. الطالب: إرسال الطلب + حالة الطلب + الجدول الأسبوعي
4. المرشد: الطلبات + المراجعة + الموافقة
5. المنسق والأدمن (شاشات ديسكتوب)
6. الإشعارات + التحسينات + التوثيق

## الدخول
Supabase Auth بالإيميل. الإيميل بيتكوّن من الكود الجامعي: `<code>@mti.edu.eg`،
والمستخدم بيكتب الكود بس. الحسابات بيعملها الأدمن، مفيش تسجيل ذاتي.

## مسائل مفتوحة (مستنية رد الكلية)
- الحد الأدنى للساعات في الترم (`programs.min_credits_per_term` = null حاليًا)
- متطلب دائري في اللائحة بين ELTE 307 و ELTE 313 (اتحل مؤقتًا: 307 قبل 313)
- هل BENG 103 متطلب لـ BENG 104، وهل PHY 107 متطلب لـ PHY 108 (موجودين في الـ Chart بس)
- لائحة 2022 (مصدرها PDF اللائحة والـ Prerequisite Chart): مجموع الخطة 160 ساعة (136 إجباري + 24 اختياري)، والمتطلبات اتقرت من أسهم الـ chart
  فلازم تتراجع. قايمة المواد الاختيارية (UR / Major / FR) مش موجودة في الملف، فالمجموعات `UR_ELEC` (6) و`MAJ_ELEC` (15) و`FR_ELEC` (3) فاضية
  لحد ما مسئول النظام يضيف موادها. كودين في الـ chart مكتوبين `TRN X11` و`HUM X41` بالشكل ده (محتاجين كود حقيقي من الكلية).
