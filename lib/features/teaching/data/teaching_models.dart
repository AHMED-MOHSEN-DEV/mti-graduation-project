import '../../../core/utils/formatters.dart';
import '../../courses/data/offered_section.dart';

/// شعبة بيدرّسها عضو هيئة التدريس في الفصل الحالي (صف من `instructor_sections()`).
class TeachingSection {
  const TeachingSection({
    required this.sectionId,
    required this.courseId,
    required this.code,
    required this.title,
    required this.credits,
    required this.sectionNo,
    required this.capacity,
    required this.enrolledCount,
    required this.confirmedCount,
    required this.semesterLabel,
    required this.meetings,
  });

  factory TeachingSection.fromJson(Map<String, dynamic> json) {
    final semester = Map<String, dynamic>.from(json['semester'] as Map);
    return TeachingSection(
      sectionId: json['section_id'] as int,
      courseId: json['course_id'] as int,
      code: json['code'] as String,
      title: json['title'] as String,
      credits: json['credits'] as int,
      sectionNo: json['section_no'] as int,
      capacity: json['capacity'] as int,
      enrolledCount: json['enrolled_count'] as int,
      confirmedCount: (json['confirmed_count'] as num?)?.toInt() ?? 0,
      semesterLabel: '${termLabel(semester['term'] as String)} ${semester['academic_year']}',
      meetings: Meeting.listFromJson(json['meetings']),
    );
  }

  final int sectionId;
  final int courseId;
  final String code;
  final String title;
  final int credits;
  final int sectionNo;
  final int capacity;

  /// المحجوز (المختار + المعتمد)، والمعتمد بس هو اللي بيظهر في كشف الطلاب.
  final int enrolledCount;
  final int confirmedCount;
  final String semesterLabel;
  final List<Meeting> meetings;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final c = code.toLowerCase();
    return c.contains(q) ||
        c.replaceAll(' ', '').contains(q.replaceAll(' ', '')) ||
        title.toLowerCase().contains(q);
  }
}

/// طالب معتمد تسجيله في شعبة، ودرجته (`null` = لسه مترصدتش).
class RosterStudent {
  const RosterStudent({
    required this.studentId,
    required this.universityCode,
    required this.fullName,
    required this.isImprovement,
    this.grade,
  });

  factory RosterStudent.fromJson(Map<String, dynamic> json) => RosterStudent(
        studentId: json['student_id'] as String,
        universityCode: json['university_code'] as String,
        fullName: json['full_name'] as String,
        isImprovement: json['is_improvement'] as bool? ?? false,
        grade: json['grade'] as String?,
      );

  final String studentId;
  final String universityCode;
  final String fullName;
  final bool isImprovement;
  final String? grade;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        universityCode.toLowerCase().contains(q) ||
        fullName.toLowerCase().contains(q);
  }
}
