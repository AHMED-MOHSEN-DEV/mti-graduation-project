import '../../courses/data/offered_section.dart';

/// فصل دراسي في النظرة العامة.
class OverviewSemester {
  const OverviewSemester({
    required this.id,
    required this.academicYear,
    required this.term,
    this.addDeadline,
    this.registrationOpens,
  });

  factory OverviewSemester.fromJson(Map<String, dynamic> json) =>
      OverviewSemester(
        id: json['id'] as int,
        academicYear: json['academic_year'] as String,
        term: json['term'] as String,
        addDeadline: _date(json['add_deadline']),
        registrationOpens: _date(json['registration_opens']),
      );

  final int id;
  final String academicYear;
  final String term;
  final DateTime? addDeadline;
  final DateTime? registrationOpens;

  static DateTime? _date(Object? v) =>
      v == null ? null : DateTime.parse(v as String);
}

/// نتيجة `staff_overview()`: أرقام الفصل الحالي.
class StaffOverview {
  const StaffOverview({
    required this.pendingAdvisor,
    required this.pendingCoordinator,
    required this.approved,
    required this.rejected,
    required this.draft,
    required this.studentsTotal,
    required this.studentsActive,
    required this.sectionsTotal,
    required this.sectionsFull,
    required this.sectionsNearlyFull,
    required this.waitlist,
    required this.warnings,
    this.semester,
  });

  factory StaffOverview.fromJson(Map<String, dynamic> json) {
    final requests = Map<String, dynamic>.from(json['requests'] as Map);
    final students = Map<String, dynamic>.from(json['students'] as Map);
    final sections = Map<String, dynamic>.from(json['sections'] as Map);
    int n(Map<String, dynamic> m, String k) => (m[k] as num?)?.toInt() ?? 0;

    return StaffOverview(
      semester: json['semester'] == null
          ? null
          : OverviewSemester.fromJson(
              Map<String, dynamic>.from(json['semester'] as Map),
            ),
      pendingAdvisor: n(requests, 'pending_advisor'),
      pendingCoordinator: n(requests, 'pending_coordinator'),
      approved: n(requests, 'approved'),
      rejected: n(requests, 'rejected'),
      draft: n(requests, 'draft'),
      studentsTotal: n(students, 'total'),
      studentsActive: n(students, 'active'),
      sectionsTotal: n(sections, 'total'),
      sectionsFull: n(sections, 'full'),
      sectionsNearlyFull: n(sections, 'nearly_full'),
      waitlist: (json['waitlist'] as num?)?.toInt() ?? 0,
      warnings: (json['warnings'] as num?)?.toInt() ?? 0,
    );
  }

  final OverviewSemester? semester;
  final int pendingAdvisor;
  final int pendingCoordinator;
  final int approved;
  final int rejected;
  final int draft;
  final int studentsTotal;
  final int studentsActive;
  final int sectionsTotal;
  final int sectionsFull;
  final int sectionsNearlyFull;
  final int waitlist;
  final int warnings;

  int get requestsTotal =>
      pendingAdvisor + pendingCoordinator + approved + rejected + draft;
}

/// شعبة في الفصل: مادتها ومدرسها وسعتها وعدد المسجلين وقائمة الانتظار.
class StaffSection {
  const StaffSection({
    required this.sectionId,
    required this.semesterId,
    required this.courseId,
    required this.code,
    required this.title,
    required this.credits,
    required this.sectionNo,
    required this.capacity,
    required this.enrolledCount,
    required this.confirmedCount,
    required this.waitlistCount,
    required this.meetings,
    this.instructorId,
    this.instructorName,
    this.groupName,
    this.linkedTo,
    this.linkedCodes = const [],
  });

  factory StaffSection.fromJson(Map<String, dynamic> json) => StaffSection(
    sectionId: json['section_id'] as int,
    semesterId: json['semester_id'] as int,
    courseId: json['course_id'] as int,
    code: json['code'] as String,
    title: json['title'] as String,
    credits: json['credits'] as int,
    sectionNo: json['section_no'] as int,
    instructorId: json['instructor_id'] as String?,
    instructorName: json['instructor_name'] as String?,
    capacity: json['capacity'] as int,
    enrolledCount: json['enrolled_count'] as int,
    confirmedCount: (json['confirmed_count'] as num?)?.toInt() ?? 0,
    waitlistCount: (json['waitlist_count'] as num?)?.toInt() ?? 0,
    meetings: Meeting.listFromJson(json['meetings']),
    groupName: json['group_name'] as String?,
    linkedTo: json['linked_to'] as int?,
    linkedCodes: [
      for (final c in json['linked_codes'] as List? ?? const []) c as String,
    ],
  );

  final int sectionId;
  final int semesterId;
  final int courseId;
  final String code;
  final String title;
  final int credits;
  final int sectionNo;
  final String? instructorId;
  final String? instructorName;

  /// المجموعة في جدول الكلية لو الشعبة اترفعت من Excel.
  final String? groupName;

  /// شعبة مادة من لائحة تانية بتحضر مع شعبة أصل (معادلة المواد): مواعيدها نسخة من الأصل.
  final int? linkedTo;

  /// الأصل: أكواد المواد اللي بتحضر معاه. المربوطة: كود الأصل.
  final List<String> linkedCodes;

  bool get isLinked => linkedTo != null;
  final int capacity;

  /// المحجوز (مختارة + المعتمد).
  final int enrolledCount;

  /// المعتمد فقط.
  final int confirmedCount;
  final int waitlistCount;
  final List<Meeting> meetings;

  double get fill =>
      capacity == 0 ? 0 : (enrolledCount / capacity).clamp(0, 1).toDouble();
  bool get isFull => enrolledCount >= capacity;

  /// 90% فأكتر ومش ممتلئة.
  bool get isNearlyFull => !isFull && enrolledCount * 10 >= capacity * 9;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final c = code.toLowerCase();
    return c.contains(q) ||
        c.replaceAll(' ', '').contains(q.replaceAll(' ', '')) ||
        title.toLowerCase().contains(q) ||
        (instructorName?.toLowerCase().contains(q) ?? false);
  }
}

/// إنذار أكاديمي (معدل فصلي أقل من 2.0 في فصل رئيسي).
class StaffWarning {
  const StaffWarning({
    required this.studentId,
    required this.universityCode,
    required this.fullName,
    required this.programName,
    required this.academicYear,
    required this.term,
    required this.semesterGpa,
  });

  factory StaffWarning.fromJson(Map<String, dynamic> json) => StaffWarning(
    studentId: json['student_id'] as String,
    universityCode: json['university_code'] as String,
    fullName: json['full_name'] as String,
    programName: json['program_name'] as String,
    academicYear: json['academic_year'] as String,
    term: json['term'] as String,
    semesterGpa: (json['semester_gpa'] as num).toDouble(),
  );

  final String studentId;
  final String universityCode;
  final String fullName;
  final String programName;
  final String academicYear;
  final String term;
  final double semesterGpa;
}
