import '../../registration/data/registration.dart';

/// صف من `advisor_students()`.
class AdvisedStudent {
  const AdvisedStudent({
    required this.studentId,
    required this.universityCode,
    required this.fullName,
    required this.programName,
    required this.status,
    required this.earnedCredits,
    required this.programCredits,
    required this.level,
    required this.warningsCount,
    this.gpa,
    this.requestStatus,
  });

  factory AdvisedStudent.fromJson(Map<String, dynamic> json) => AdvisedStudent(
        studentId: json['student_id'] as String,
        universityCode: json['university_code'] as String,
        fullName: json['full_name'] as String,
        programName: json['program_name'] as String,
        status: json['status'] as String? ?? 'active',
        gpa: (json['gpa'] as num?)?.toDouble(),
        earnedCredits: json['earned_credits'] as int? ?? 0,
        programCredits: json['program_credits'] as int? ?? 0,
        level: json['level'] as String? ?? '',
        requestStatus: json['request_status'] == null
            ? null
            : RequestStatus.parse(json['request_status'] as String),
        warningsCount: (json['warnings_count'] as num?)?.toInt() ?? 0,
      );

  final String studentId;
  final String universityCode;
  final String fullName;
  final String programName;
  final String status;
  final double? gpa;
  final int earnedCredits;
  final int programCredits;
  final String level;

  /// حالة طلب الفصل الحالي، أو null لو الطالب لسه معملش طلب.
  final RequestStatus? requestStatus;
  final int warningsCount;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        universityCode.toLowerCase().contains(q) ||
        fullName.toLowerCase().contains(q);
  }
}
