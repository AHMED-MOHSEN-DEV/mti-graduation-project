/// كشف الدرجات زي ما بيرجع من `my_transcript()` / `student_transcript()`.
/// كل الأرقام (المعدلات والساعات) محسوبة في الداتابيز، وهنا قراءة بس.
class Transcript {
  const Transcript({
    required this.student,
    required this.gpa,
    required this.earnedCredits,
    required this.level,
    required this.semesters,
  });

  factory Transcript.fromJson(Map<String, dynamic> json) {
    final summary = Map<String, dynamic>.from(json['summary'] as Map? ?? const {});
    return Transcript(
      student: TranscriptStudent.fromJson(Map<String, dynamic>.from(json['student'] as Map)),
      gpa: (summary['gpa'] as num?)?.toDouble(),
      earnedCredits: (summary['earned_credits'] as num?)?.toInt() ?? 0,
      level: summary['level'] as String?,
      semesters: [
        for (final s in json['semesters'] as List? ?? const [])
          TranscriptSemester.fromJson(Map<String, dynamic>.from(s as Map)),
      ],
    );
  }

  final TranscriptStudent student;
  final double? gpa;
  final int earnedCredits;
  final String? level;
  final List<TranscriptSemester> semesters;

  bool get isEmpty => semesters.isEmpty;
}

class TranscriptStudent {
  const TranscriptStudent({
    required this.id,
    required this.universityCode,
    required this.fullName,
    required this.programCode,
    required this.programName,
    required this.regulationCode,
    required this.regulationName,
    required this.programCredits,
    this.status,
    this.admissionYear,
    this.admissionTerm,
  });

  factory TranscriptStudent.fromJson(Map<String, dynamic> json) {
    final admission = json['admission'] as Map?;
    return TranscriptStudent(
      id: json['id'] as String,
      universityCode: json['university_code'] as String,
      fullName: json['full_name'] as String,
      status: json['status'] as String?,
      programCode: json['program_code'] as String,
      programName: json['program_name'] as String,
      regulationCode: json['regulation_code'] as String,
      regulationName: json['regulation_name'] as String,
      programCredits: (json['program_credits'] as num?)?.toInt() ?? 0,
      admissionYear: admission?['academic_year'] as String?,
      admissionTerm: admission?['term'] as String?,
    );
  }

  final String id;
  final String universityCode;
  final String fullName;
  final String? status;
  final String programCode;
  final String programName;
  final String regulationCode;
  final String regulationName;
  final int programCredits;
  final String? admissionYear;
  final String? admissionTerm;
}

class TranscriptSemester {
  const TranscriptSemester({
    required this.semesterId,
    required this.academicYear,
    required this.term,
    required this.attemptedCredits,
    required this.earnedCredits,
    required this.courses,
    this.semesterGpa,
    this.cumulativeGpa,
  });

  factory TranscriptSemester.fromJson(Map<String, dynamic> json) => TranscriptSemester(
        semesterId: json['semester_id'] as int,
        academicYear: json['academic_year'] as String,
        term: json['term'] as String,
        semesterGpa: (json['semester_gpa'] as num?)?.toDouble(),
        cumulativeGpa: (json['cumulative_gpa'] as num?)?.toDouble(),
        attemptedCredits: (json['attempted_credits'] as num?)?.toInt() ?? 0,
        earnedCredits: (json['earned_credits'] as num?)?.toInt() ?? 0,
        courses: [
          for (final c in json['courses'] as List? ?? const [])
            TranscriptCourse.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
      );

  final int semesterId;
  final String academicYear;

  /// `fall` / `spring` / `summer`
  final String term;
  final double? semesterGpa;
  final double? cumulativeGpa;
  final int attemptedCredits;
  final int earnedCredits;
  final List<TranscriptCourse> courses;
}

class TranscriptCourse {
  const TranscriptCourse({
    required this.code,
    required this.title,
    required this.credits,
    required this.isImprovement,
    required this.countsInGpa,
    this.grade,
    this.points,
  });

  factory TranscriptCourse.fromJson(Map<String, dynamic> json) => TranscriptCourse(
        code: json['code'] as String,
        title: json['title'] as String,
        credits: (json['credits'] as num).toInt(),
        grade: json['grade'] as String?,
        points: (json['points'] as num?)?.toDouble(),
        isImprovement: json['is_improvement'] as bool? ?? false,
        countsInGpa: json['counts_in_gpa'] as bool? ?? false,
      );

  final String code;
  final String title;
  final int credits;

  /// null = النتيجة لسه متعلنتش.
  final String? grade;
  final double? points;
  final bool isImprovement;
  final bool countsInGpa;
}
