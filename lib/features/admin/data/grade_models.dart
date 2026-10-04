import '../../../core/utils/formatters.dart';
import '../../../core/l10n/l10n.dart';

/// صف من `admin_list_students()`.
class AdminStudent {
  const AdminStudent({
    required this.id,
    required this.universityCode,
    required this.fullName,
    required this.program,
    required this.status,
    required this.earnedCredits,
    required this.totalCredits,
    required this.level,
    this.gpa,
  });

  factory AdminStudent.fromJson(Map<String, dynamic> json) => AdminStudent(
        id: json['id'] as String,
        universityCode: json['university_code'] as String,
        fullName: json['full_name'] as String,
        program: json['program'] as String,
        status: json['status'] as String,
        gpa: (json['gpa'] as num?)?.toDouble(),
        earnedCredits: json['earned_credits'] as int? ?? 0,
        totalCredits: json['total_credits'] as int,
        level: json['level'] as String? ?? '',
      );

  final String id;
  final String universityCode;
  final String fullName;
  final String program;
  final String status;

  /// null للطالب اللي لسه معندوش درجات.
  final double? gpa;
  final int earnedCredits;
  final int totalCredits;
  final String level;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        universityCode.toLowerCase().contains(q) ||
        fullName.toLowerCase().contains(q);
  }
}

/// فصل دراسي ممكن تتسجل عليه درجة.
class SemesterOption {
  const SemesterOption({
    required this.id,
    required this.academicYear,
    required this.term,
    required this.isCurrent,
  });

  factory SemesterOption.fromJson(Map<String, dynamic> json) => SemesterOption(
        id: json['id'] as int,
        academicYear: json['academic_year'] as String,
        term: json['term'] as String,
        isCurrent: json['is_current'] as bool? ?? false,
      );

  final int id;
  final String academicYear;
  final String term;
  final bool isCurrent;

  String get label =>
      semesterLabel(academicYear, term) + (isCurrent ? tr.current : '');
}
