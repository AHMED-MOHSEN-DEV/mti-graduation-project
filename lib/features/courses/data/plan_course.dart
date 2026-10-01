import '../../../core/utils/formatters.dart';

/// محاولة واحدة للمادة في فصل معين.
class PlanAttempt {
  const PlanAttempt({
    required this.semesterId,
    required this.academicYear,
    required this.term,
    this.grade,
  });

  factory PlanAttempt.fromJson(Map<String, dynamic> json) => PlanAttempt(
        semesterId: json['semester_id'] as int,
        academicYear: json['academic_year'] as String,
        term: json['term'] as String,
        grade: json['grade'] as String?,
      );

  final int semesterId;
  final String academicYear;
  final String term;

  /// null لحد ما الدرجة تترصد.
  final String? grade;

  String get semester => semesterLabel(academicYear, term);
}

class PlanPrerequisite {
  const PlanPrerequisite({
    required this.code,
    required this.title,
    required this.minGrade,
    required this.passed,
  });

  factory PlanPrerequisite.fromJson(Map<String, dynamic> json) =>
      PlanPrerequisite(
        code: json['code'] as String,
        title: json['title'] as String,
        minGrade: json['min_grade'] as String? ?? '',
        passed: json['passed'] as bool? ?? false,
      );

  final String code;
  final String title;
  final String minGrade;
  final bool passed;
}

/// حالة المادة عند الطالب، زي ما بترجع من الداتابيز.
enum PlanStatus {
  passed,
  registered,
  failed,
  remaining;

  static PlanStatus parse(Object? value) => values.firstWhere(
        (s) => s.name == value,
        orElse: () => remaining,
      );
}

/// صف من `my_study_plan()` أو `admin_student_plan()`.
class PlanCourse {
  const PlanCourse({
    required this.courseId,
    required this.code,
    required this.title,
    required this.credits,
    required this.kind,
    required this.phase,
    required this.requirement,
    required this.status,
    required this.prereqsMet,
    required this.offered,
    required this.prerequisites,
    required this.attempts,
    this.electiveGroup,
    this.planYear,
    this.planTerm,
    this.grade,
  });

  factory PlanCourse.fromJson(Map<String, dynamic> json) => PlanCourse(
        courseId: json['course_id'] as int,
        code: json['code'] as String,
        title: json['title'] as String,
        credits: json['credits'] as int,
        kind: json['kind'] as String,
        phase: json['phase'] as String,
        requirement: json['requirement'] as String,
        electiveGroup: json['elective_group'] as String?,
        planYear: json['plan_year'] as int?,
        planTerm: json['plan_term'] as int?,
        grade: json['grade'] as String?,
        status: PlanStatus.parse(json['status']),
        prereqsMet: json['prereqs_met'] as bool? ?? true,
        offered: json['offered'] as bool? ?? false,
        prerequisites: [
          for (final p in json['prerequisites'] as List? ?? const [])
            PlanPrerequisite.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
        attempts: [
          for (final a in json['attempts'] as List? ?? const [])
            PlanAttempt.fromJson(Map<String, dynamic>.from(a as Map)),
        ],
      );

  final int courseId;
  final String code;
  final String title;
  final int credits;
  final String kind;
  final String phase;
  final String requirement;
  final String? electiveGroup;

  /// السنة (0 = إعدادي) والترم (1 / 2) في الخطة، أو null.
  final int? planYear;
  final int? planTerm;

  /// التقدير المحسوب للمادة (الأعلى لو نجح، أو آخر محاولة).
  final String? grade;
  final PlanStatus status;

  /// كل المتطلبات السابقة متحققة.
  final bool prereqsMet;

  /// ليها سكشن مطروح في الترم الحالي.
  final bool offered;
  final List<PlanPrerequisite> prerequisites;
  final List<PlanAttempt> attempts;

  bool get isElective => requirement == 'elective';
}

/// أرقام التقدم في الخطة، للعرض بس (التجميع من الصفوف الراجعة).
class PlanProgress {
  PlanProgress(List<PlanCourse> courses)
      : passedCourses =
            courses.where((c) => c.status == PlanStatus.passed).length,
        registeredCourses =
            courses.where((c) => c.status == PlanStatus.registered).length,
        failedCourses =
            courses.where((c) => c.status == PlanStatus.failed).length;

  final int passedCourses;
  final int registeredCourses;
  final int failedCourses;
}
