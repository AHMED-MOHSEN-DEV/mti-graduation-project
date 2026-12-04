import '../../auth/data/user_role.dart';
import '../../../core/l10n/l10n.dart';

/// الحالات الدراسية للطالب، زي ما هي في `students.status`.
Map<String, String> get studentStatuses => {
  'active': tr.active2,
  'postponed': tr.postponed,
  'withdrawn': tr.withdrawn,
  'dismissed': tr.dismissed,
  'graduated': tr.graduate,
};

/// صف من `sm_list_users()`.
class ManagedUser {
  const ManagedUser({
    required this.id,
    required this.universityCode,
    required this.fullName,
    required this.role,
    required this.recordCount,
    this.phone,
    this.status,
    this.programId,
    this.programCode,
    this.advisorId,
    this.advisorName,
    this.admissionSemester,
    this.regulationCode,
    this.staffProgramIds = const [],
  });

  factory ManagedUser.fromJson(Map<String, dynamic> json) => ManagedUser(
    id: json['id'] as String,
    universityCode: json['university_code'] as String,
    fullName: json['full_name'] as String,
    role: UserRole.tryParse(json['role']) ?? UserRole.advisor,
    phone: json['phone'] as String?,
    status: json['status'] as String?,
    programId: json['program_id'] as int?,
    programCode: json['program_code'] as String?,
    advisorId: json['advisor_id'] as String?,
    advisorName: json['advisor_name'] as String?,
    admissionSemester: json['admission_semester'] as int?,
    recordCount: (json['record_count'] as num?)?.toInt() ?? 0,
    regulationCode: json['regulation_code'] as String?,
    staffProgramIds: [
      for (final id in json['staff_program_ids'] as List? ?? const [])
        (id as num).toInt(),
    ],
  );

  final String id;
  final String universityCode;
  final String fullName;
  final UserRole role;
  final String? phone;

  /// للطلاب بس.
  final String? status;
  final int? programId;
  final String? programCode;
  final String? advisorId;
  final String? advisorName;
  final int? admissionSemester;

  /// كود لائحة برنامج الطالب.
  final String? regulationCode;

  /// للمنسق: البرامج اللي بينسقها. فاضية = كل البرامج.
  final List<int> staffProgramIds;

  /// عدد درجات وتسجيلات الطالب؛ لو أكبر من صفر مينفعش يتغير برنامجه.
  final int recordCount;

  bool get isStudent => role == UserRole.student;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        universityCode.toLowerCase().contains(q) ||
        fullName.toLowerCase().contains(q);
  }
}

/// برنامج دراسي (صف من `programs`).
class ProgramOption {
  const ProgramOption({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.totalCredits,
    this.nameEn = '',
    this.regulationId,
    this.maxMainTerms = 20,
    this.minCreditsPerTerm,
    this.departmentId,
  });

  factory ProgramOption.fromJson(Map<String, dynamic> json) => ProgramOption(
    id: json['id'] as int,
    code: json['code'] as String,
    nameAr: json['name_ar'] as String,
    nameEn: json['name_en'] as String? ?? '',
    totalCredits: json['total_credits'] as int,
    regulationId: json['regulation_id'] as int?,
    maxMainTerms: json['max_main_terms'] as int? ?? 20,
    minCreditsPerTerm: json['min_credits_per_term'] as int?,
    departmentId: json['department_id'] as int?,
  );

  final int id;
  final String code;
  final String nameAr;
  final String nameEn;

  /// الاسم بلغة التطبيق الحالية (الإنجليزي لو متسجل، وإلا العربي).
  String get displayName =>
      currentLocale.languageCode == 'en' && nameEn.isNotEmpty ? nameEn : nameAr;
  final int totalCredits;
  final int? regulationId;
  final int maxMainTerms;

  /// null = اللائحة لسه مش محددة الحد الأدنى.
  final int? minCreditsPerTerm;

  /// القسم (التخصص الرئيسي)؛ null = من غير قسم.
  final int? departmentId;
}

/// قسم (التخصص الرئيسي): بيضم برامج (التخصصات الفرعية)، زي الهندسة الكهربائية ← اتصالات وتحكم.
class Department {
  const Department({
    required this.id,
    required this.code,
    required this.nameAr,
    this.nameEn = '',
  });

  factory Department.fromJson(Map<String, dynamic> json) => Department(
    id: json['id'] as int,
    code: json['code'] as String,
    nameAr: json['name_ar'] as String,
    nameEn: json['name_en'] as String? ?? '',
  );

  final int id;
  final String code;
  final String nameAr;
  final String nameEn;

  String get displayName =>
      currentLocale.languageCode == 'en' && nameEn.isNotEmpty ? nameEn : nameAr;
}

/// نتيجة إنشاء حساب أو إعادة تعيين كلمة سر: الكود + كلمة السر (بتظهر مرة واحدة).
class AccountResult {
  const AccountResult({required this.result, this.id, this.password});

  /// `ok` أو كود الرفض.
  final String result;
  final String? id;
  final String? password;

  bool get ok => result == 'ok';
}

class ImportRowResult {
  const ImportRowResult({
    required this.row,
    required this.code,
    required this.name,
    required this.result,
    this.password,
  });

  factory ImportRowResult.fromJson(Map<String, dynamic> json) =>
      ImportRowResult(
        row: json['row'] as int,
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
        result: json['result'] as String,
        password: json['password'] as String?,
      );

  /// رقم الصف في الملف (من 1، من غير الـ header).
  final int row;
  final String code;
  final String name;
  final String result;
  final String? password;

  bool get ok => result == 'ok';
}

/// عدد صفوف قسم من النسخة الكاملة وكام واحد فشل.
class SectionCount {
  const SectionCount({required this.total, required this.failed});

  final int total;
  final int failed;
}

/// نتيجة `sm_import_users` و `sm_import_rows` و `sm_import_package`.
class ImportReport {
  const ImportReport({
    required this.result,
    required this.applied,
    required this.dryRun,
    required this.total,
    required this.failed,
    required this.rows,
    this.sections = const {},
    this.notes = const [],
    this.planCredits,
    this.programCredits,
    this.planCourses,
    this.courseCount,
  });

  factory ImportReport.fromJson(Map<String, dynamic> json) => ImportReport(
    result: json['result'] as String,
    applied: json['applied'] as bool? ?? false,
    dryRun: json['dry_run'] as bool? ?? false,
    total: json['total'] as int? ?? 0,
    failed: json['failed'] as int? ?? 0,
    rows: [
      for (final r in json['rows'] as List? ?? const [])
        ImportRowResult.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
    notes: [
      for (final r in json['notes'] as List? ?? const [])
        ImportRowResult.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
    sections: {
      for (final e in (json['sections'] as Map? ?? const {}).entries)
        e.key as String: SectionCount(
          total: (e.value as Map)['total'] as int? ?? 0,
          failed: (e.value as Map)['failed'] as int? ?? 0,
        ),
    },
    planCredits: json['plan_credits'] as int?,
    programCredits: json['program_credits'] as int?,
    planCourses: json['plan_courses'] as int?,
    courseCount: json['course_count'] as int?,
  );

  /// لمعالج اللائحة بس: مجموع ساعات الخطة (إجباري + الحد الأدنى للمجموعات) وساعات البرنامج.
  final int? planCredits;
  final int? programCredits;

  /// لمعالج اللائحة بس: عدد مواد الخطة، والعدد المكتوب في اللائحة (لو اتكتب).
  final int? planCourses;
  final int? courseCount;

  /// للنسخة الكاملة بس: أرقام كل قسم (لوائح، مواد، حسابات...).
  final Map<String, SectionCount> sections;

  /// ملاحظات مش بتمنع الاستيراد (زي مادة اتعرفت بأقرب اسم)، بنفس شكل الصفوف و`result` كود الملاحظة.
  final List<ImportRowResult> notes;

  /// `ok` أو كود رفض عام (`not_allowed` / `empty` / `too_many`).
  final String result;

  /// الصفوف اتضافت فعلًا.
  final bool applied;
  final bool dryRun;
  final int total;
  final int failed;
  final List<ImportRowResult> rows;

  bool get allValid => result == 'ok' && failed == 0;
  Iterable<ImportRowResult> get errors => rows.where((r) => !r.ok);
}

/// مرشد ومعاه عدد طلابه وأقصى عدد مسموح له (`sm_advisor_loads()`).
class AdvisorLoad {
  const AdvisorLoad({
    required this.advisorId,
    required this.universityCode,
    required this.fullName,
    required this.students,
    this.capacity,
    this.programs = const [],
  });

  factory AdvisorLoad.fromJson(Map<String, dynamic> json) => AdvisorLoad(
    advisorId: json['advisor_id'] as String,
    universityCode: json['university_code'] as String,
    fullName: json['full_name'] as String,
    students: json['students'] as int? ?? 0,
    capacity: json['capacity'] as int?,
    programs: [for (final p in json['programs'] as List? ?? const []) '$p'],
  );

  final String advisorId;
  final String universityCode;
  final String fullName;
  final int students;

  /// null = من غير حد (ومش بياخد طلاب في التوزيع التلقائي).
  final int? capacity;

  /// أكواد برامج طلابه.
  final List<String> programs;

  bool get isFull => capacity != null && students >= capacity!;
}

/// نتيجة `sm_distribute_advisees`: مين هيروح لمين.
class DistributionReport {
  const DistributionReport({
    required this.result,
    required this.dryRun,
    required this.assigned,
    required this.remaining,
    required this.rows,
  });

  factory DistributionReport.fromJson(Map<String, dynamic> json) =>
      DistributionReport(
        result: json['result'] as String? ?? 'ok',
        dryRun: json['dry_run'] as bool? ?? true,
        assigned: json['assigned'] as int? ?? 0,
        remaining: json['remaining'] as int? ?? 0,
        rows: [
          for (final r in json['rows'] as List? ?? const [])
            (
              student: '${(r as Map)['code']} ${r['name']}',
              advisor: '${r['advisor_code']} ${r['advisor_name']}',
            ),
        ],
      );

  final String result;
  final bool dryRun;
  final int assigned;
  final int remaining;
  final List<({String student, String advisor})> rows;
}

/// نتيجة `sm_assign_advisees`: تعيين لستة طلاب لدكتور (أو شيل مرشدهم).
class AssignReport {
  const AssignReport({
    required this.result,
    this.assigned = 0,
    this.moved = 0,
    this.already = 0,
    this.unknown = const [],
    this.notStudents = const [],
    this.load,
    this.capacity,
  });

  factory AssignReport.fromJson(Map<String, dynamic> json) {
    List<String> codes(Object? v) => [
      for (final c in v as List? ?? const []) '$c',
    ];
    return AssignReport(
      result: json['result'] as String? ?? 'ok',
      assigned: json['assigned'] as int? ?? 0,
      moved: json['moved'] as int? ?? 0,
      already: json['already'] as int? ?? 0,
      unknown: codes(json['unknown']),
      notStudents: codes(json['not_students']),
      load: json['load'] as int?,
      capacity: json['capacity'] as int?,
    );
  }

  final String result;

  /// هيتعينوا جداد عند الدكتور ده.
  final int assigned;

  /// منهم كانوا مع دكتور تاني.
  final int moved;

  /// معاه بالفعل.
  final int already;
  final List<String> unknown;
  final List<String> notStudents;

  /// عدد طلابه بعد التعيين، والحد بتاعه.
  final int? load;
  final int? capacity;

  bool get ok => result == 'ok';
}

/// اللي هيتأثر لو الحساب اتحذف (`sm_user_delete_impact`).
class DeleteImpact {
  const DeleteImpact({
    required this.result,
    this.grades = 0,
    this.enrollments = 0,
    this.requests = 0,
    this.warnings = 0,
    this.advisees = 0,
    this.sections = 0,
    this.reviewed = 0,
    this.pendingReview = 0,
  });

  factory DeleteImpact.fromJson(Map<String, dynamic> json) {
    int n(String key) => (json[key] as num?)?.toInt() ?? 0;
    return DeleteImpact(
      result: json['result'] as String,
      grades: n('grades'),
      enrollments: n('enrollments'),
      requests: n('requests'),
      warnings: n('warnings'),
      advisees: n('advisees'),
      sections: n('sections'),
      reviewed: n('reviewed'),
      pendingReview: n('pending_review'),
    );
  }

  /// `ok` أو سبب إن الحساب مينفعش يتحذف (`cannot_delete_self` / `last_system_manager` / ...).
  final String result;
  final int grades;
  final int enrollments;
  final int requests;
  final int warnings;
  final int advisees;
  final int sections;
  final int reviewed;
  final int pendingReview;

  bool get ok => result == 'ok';

  bool get isEmpty =>
      grades +
          enrollments +
          requests +
          warnings +
          advisees +
          sections +
          reviewed +
          pendingReview ==
      0;
}

/// كلمة السر المحفوظة لحساب (`sm_reveal_password`).
class RevealedPassword {
  const RevealedPassword({required this.result, this.password, this.updatedAt});

  final String result;
  final String? password;
  final DateTime? updatedAt;

  bool get ok => result == 'ok';
}
