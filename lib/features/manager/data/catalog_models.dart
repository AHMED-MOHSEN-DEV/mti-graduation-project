import '../../../core/l10n/l10n.dart';

/// لائحة: حدود الساعات اللي بتطبقها قواعد التسجيل على كل برامجها.
class Regulation {
  const Regulation({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.maxCreditsDefault,
    required this.maxCreditsHigh,
    required this.highGpaThreshold,
    required this.maxCreditsSummer,
    this.nameEn,
    this.effectiveYear,
    this.isPublished = true,
    this.maxCreditsLow,
    this.lowGpaThreshold = 2.0,
    this.maxCreditsSummerLow,
    this.warningGpaThreshold = 2.0,
    this.levelThresholds = const [20, 40, 60, 80],
    this.gradeLetters,
    this.retakeMaxGrade,
    this.maxImprovements,
    this.studySystem = 'credit_hours',
    this.courseCount,
  });

  factory Regulation.fromJson(Map<String, dynamic> json) => Regulation(
    id: json['id'] as int,
    code: json['code'] as String,
    nameAr: json['name_ar'] as String,
    nameEn: json['name_en'] as String?,
    effectiveYear: json['effective_year'] as int?,
    maxCreditsDefault: json['max_credits_default'] as int,
    maxCreditsHigh: json['max_credits_high'] as int,
    highGpaThreshold: (json['high_gpa_threshold'] as num).toDouble(),
    maxCreditsSummer: json['max_credits_summer'] as int,
    isPublished: json['is_published'] as bool? ?? true,
    maxCreditsLow: json['max_credits_low'] as int?,
    lowGpaThreshold: (json['low_gpa_threshold'] as num?)?.toDouble() ?? 2.0,
    maxCreditsSummerLow: json['max_credits_summer_low'] as int?,
    warningGpaThreshold:
        (json['warning_gpa_threshold'] as num?)?.toDouble() ?? 2.0,
    levelThresholds: [
      for (final v
          in json['level_thresholds'] as List? ?? const [20, 40, 60, 80])
        (v as num).toInt(),
    ],
    gradeLetters: (json['grade_letters'] as List?)?.cast<String>(),
    retakeMaxGrade: json['retake_max_grade'] as String?,
    maxImprovements: json['max_improvements'] as int?,
    studySystem: json['study_system'] as String? ?? 'credit_hours',
    courseCount: json['course_count'] as int?,
  );

  final int id;
  final String code;
  final String nameAr;

  /// نظام الدراسة: [studySystems] (credit_hours / semesters / annual).
  final String studySystem;

  /// عدد مواد خطة اللائحة (اختياري)، ومعالج اللائحة بيتأكد إن ورقة الخطة مطابقة له.
  final int? courseCount;
  final String? nameEn;

  /// الاسم بلغة التطبيق الحالية (الإنجليزي لو متسجل، وإلا العربي).
  String get displayName =>
      currentLocale.languageCode == 'en' && (nameEn ?? '').isNotEmpty
      ? nameEn!
      : nameAr;
  final int? effectiveYear;

  /// الحد الأقصى العادي، وللمعدل العالي، وفي الصيف.
  final int maxCreditsDefault;
  final int maxCreditsHigh;
  final double highGpaThreshold;
  final int maxCreditsSummer;

  /// منشورة = بتظهر لطلابها. اللائحة الجديدة بتبدأ مسودة لحد ما مسئول النظام ينشرها.
  final bool isPublished;

  /// حدود اختيارية: لمعدل أقل من [lowGpaThreshold]، وفي الصيف لمعدل أقل من [highGpaThreshold].
  /// فاضية = بتتطبق الحدود العادية.
  final int? maxCreditsLow;
  final double lowGpaThreshold;
  final int? maxCreditsSummerLow;

  /// المعدل الفصلي الأقل منه بيتسجل إنذار أكاديمي.
  final double warningGpaThreshold;

  /// نسب الساعات المجتازة اللي بتحدد المستويات من 1 لـ 4 (والخامس أعلى من الرابع).
  final List<int> levelThresholds;

  /// التقديرات المسموح بيها في اللائحة. null = كل جدول التقديرات.
  final List<String>? gradeLetters;

  /// أقصى تقدير للمادة المعادة بعد الرسوب (زي B+ في لائحة 2022). null = من غير حد.
  final String? retakeMaxGrade;

  /// أقصى عدد مرات تحسين خلال الدراسة. null = مفتوح.
  final int? maxImprovements;

  String get rulesLabel => tr.regRulesLabel(
    warningGpaThreshold.toStringAsFixed(2),
    levelThresholds.join('/'),
  );

  String get gradingLabel => tr.regGradingLabel(
    retakeMaxGrade ?? tr.regNoCap,
    maxImprovements?.toString() ?? tr.regUnlimited,
  );

  String get limitsLabel {
    String gpa(double v) => v.toStringAsFixed(2);
    final parts = [
      tr.limitMax(maxCreditsDefault),
      tr.limitHigh(maxCreditsHigh, gpa(highGpaThreshold)),
      if (maxCreditsLow != null)
        tr.limitLow(maxCreditsLow!, gpa(lowGpaThreshold)),
      maxCreditsSummerLow != null
          ? tr.limitSummerLow(
              maxCreditsSummer,
              maxCreditsSummerLow!,
              gpa(highGpaThreshold),
            )
          : tr.limitSummer(maxCreditsSummer),
    ];
    return parts.join(tr.limitJoin);
  }
}

class CourseInfo {
  const CourseInfo({
    required this.id,
    required this.code,
    required this.title,
    required this.credits,
    required this.lectureHours,
    required this.exerciseHours,
    required this.labHours,
    required this.kind,
    required this.countsInGpa,
    this.minEarnedCredits,
  });

  factory CourseInfo.fromJson(Map<String, dynamic> json) => CourseInfo(
    id: json['id'] as int,
    code: json['code'] as String,
    title: json['title'] as String,
    credits: json['credits'] as int,
    lectureHours: json['lecture_hours'] as int? ?? 0,
    exerciseHours: json['exercise_hours'] as int? ?? 0,
    labHours: json['lab_hours'] as int? ?? 0,
    kind: json['kind'] as String? ?? 'regular',
    countsInGpa: json['counts_in_gpa'] as bool? ?? true,
    minEarnedCredits: json['min_earned_credits'] as int?,
  );

  final int id;
  final String code;
  final String title;
  final int credits;
  final int lectureHours;
  final int exerciseHours;
  final int labHours;

  /// `regular` / `project` / `training` / `zero_credit`
  final String kind;
  final bool countsInGpa;

  /// أقل ساعات منجزة لتسجيل المادة (زي مشروع التخرج). null = مفيش شرط.
  final int? minEarnedCredits;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final c = code.toLowerCase();
    return c.contains(q) ||
        c.replaceAll(' ', '').contains(q.replaceAll(' ', '')) ||
        title.toLowerCase().contains(q);
  }
}

/// أنواع المادة بلغة التطبيق الحالية.
Map<String, String> get courseKinds => {
  'regular': tr.courseKindRegular,
  'project': tr.courseKindProject,
  'training': tr.courseKindTraining,
  'zero_credit': tr.courseKindZeroCredit,
};

class ElectiveGroup {
  const ElectiveGroup({
    required this.id,
    required this.programId,
    required this.code,
    required this.name,
    required this.phase,
    required this.minCredits,
  });

  factory ElectiveGroup.fromJson(Map<String, dynamic> json) => ElectiveGroup(
    id: json['id'] as int,
    programId: json['program_id'] as int,
    code: json['code'] as String,
    name: json['name'] as String,
    phase: json['phase'] as String,
    minCredits: json['min_credits'] as int,
  );

  final int id;
  final int programId;
  final String code;
  final String name;
  final String phase;

  /// أقل عدد ساعات مطلوب من المجموعة.
  final int minCredits;
}

/// مادة في خطة برنامج: بياناتها + مكانها (مرحلة، إجباري/اختياري، مجموعة، سنة وترم).
class PlanEntry {
  const PlanEntry({
    required this.programId,
    required this.course,
    required this.phase,
    required this.requirement,
    this.groupId,
    this.groupName,
    this.planYear,
    this.planTerm,
  });

  factory PlanEntry.fromJson(Map<String, dynamic> json) => PlanEntry(
    programId: json['program_id'] as int,
    course: CourseInfo.fromJson(
      Map<String, dynamic>.from(json['courses'] as Map),
    ),
    phase: json['phase'] as String,
    requirement: json['requirement'] as String,
    groupId: json['elective_group_id'] as int?,
    groupName: (json['elective_groups'] as Map?)?['name'] as String?,
    planYear: json['plan_year'] as int?,
    planTerm: json['plan_term'] as int?,
  );

  final int programId;
  final CourseInfo course;
  final String phase;
  final String requirement;
  final int? groupId;
  final String? groupName;
  final int? planYear;
  final int? planTerm;

  bool get isElective => requirement == 'elective';
}

/// نتيجة حفظ (إضافة أو تعديل) عنصر في الكتالوج.
/// قواعد التقديرات في اللائحة (بتتحفظ مع اللائحة).
class RegulationGrading {
  const RegulationGrading({
    this.gradeLetters,
    this.retakeMaxGrade,
    this.maxImprovements,
  });

  /// null = كل جدول التقديرات.
  final List<String>? gradeLetters;
  final String? retakeMaxGrade;
  final int? maxImprovements;
}

class SaveResult {
  const SaveResult({required this.result, this.id});

  final String result;
  final int? id;

  bool get ok => result == 'ok';
}

/// أنظمة الدراسة المسموحة في اللائحة (نفس شرط الداتابيز).
const studySystems = ['credit_hours', 'semesters', 'annual'];

/// اسم نظام الدراسة بلغة التطبيق.
String studySystemLabel(String system) => switch (system) {
  'semesters' => tr.studySystemSemesters,
  'annual' => tr.studySystemAnnual,
  _ => tr.studySystemCreditHours,
};
