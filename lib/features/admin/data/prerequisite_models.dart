/// مادة مرتبطة بمادة تانية (متطلب ليها، أو مادة بتفتحها).
class LinkedCourse {
  const LinkedCourse({
    required this.courseId,
    required this.code,
    required this.title,
    this.minGrade,
  });

  factory LinkedCourse.fromJson(Map<String, dynamic> json) => LinkedCourse(
    courseId: json['course_id'] as int,
    code: json['code'] as String,
    title: json['title'] as String,
    minGrade: json['min_grade'] as String?,
  );

  final int courseId;
  final String code;
  final String title;

  /// أقل تقدير مطلوب في المتطلب. null في قائمة `unlocks`.
  final String? minGrade;
}

/// صف من `admin_prerequisite_map()`.
class CoursePrerequisites {
  const CoursePrerequisites({
    required this.courseId,
    required this.code,
    required this.title,
    required this.credits,
    required this.phase,
    required this.requirement,
    required this.prerequisites,
    required this.unlocks,
    this.planYear,
    this.planTerm,
    this.programId,
    this.programCode,
  });

  factory CoursePrerequisites.fromJson(Map<String, dynamic> json) =>
      CoursePrerequisites(
        planYear: json['plan_year'] as int?,
        planTerm: json['plan_term'] as int?,
        programId: json['program_id'] as int?,
        programCode: json['program_code'] as String?,
        courseId: json['course_id'] as int,
        code: json['code'] as String,
        title: json['title'] as String,
        credits: json['credits'] as int,
        phase: json['phase'] as String?,
        requirement: json['requirement'] as String?,
        prerequisites: _links(json['prerequisites']),
        unlocks: _links(json['unlocks']),
      );

  final int courseId;
  final String code;
  final String title;
  final int credits;

  /// null لو المادة مش في خطة أي برنامج.
  final String? phase;
  final String? requirement;

  /// السنة (0 = إعدادي) والترم (1 / 2) في الخطة، أو null.
  final int? planYear;
  final int? planTerm;
  final List<LinkedCourse> prerequisites;
  final List<LinkedCourse> unlocks;

  /// البرنامج اللي المتطلبات المعروضة تبعه (نفس المادة متطلباتها ممكن تختلف من برنامج للتاني).
  /// null لو المادة مش في خطة أي برنامج.
  final int? programId;
  final String? programCode;

  bool matches(String query) => matchesCourse(code, title, query);

  static List<LinkedCourse> _links(Object? json) => [
    for (final item in json as List? ?? const [])
      LinkedCourse.fromJson(Map<String, dynamic>.from(item as Map)),
  ];
}

/// صف من `admin_prerequisite_candidates()`.
class PrerequisiteCandidate {
  const PrerequisiteCandidate({
    required this.courseId,
    required this.code,
    required this.title,
    required this.allowed,
    this.reason,
  });

  factory PrerequisiteCandidate.fromJson(Map<String, dynamic> json) =>
      PrerequisiteCandidate(
        courseId: json['course_id'] as int,
        code: json['code'] as String,
        title: json['title'] as String,
        allowed: json['allowed'] as bool,
        reason: json['reason'] as String?,
      );

  final int courseId;
  final String code;
  final String title;
  final bool allowed;

  /// `same_course` / `already_exists` / `cycle_detected`، أو null لو مسموح.
  final String? reason;

  bool matches(String query) => matchesCourse(code, title, query);
}

/// بحث بالكود (بمسافة أو من غير) أو بالاسم.
bool matchesCourse(String code, String title, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final c = code.toLowerCase();
  return c.contains(q) ||
      c.replaceAll(' ', '').contains(q.replaceAll(' ', '')) ||
      title.toLowerCase().contains(q);
}
