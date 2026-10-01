import 'registration.dart';

/// طلب تسجيل مرسل للمراجعة (المرشد ثم المنسق): الطالب وملخصه الأكاديمي والمواد والساعات.
/// صف من `advisor_requests()` أو `coordinator_requests()`.
class ReviewRequest {
  const ReviewRequest({
    required this.requestId,
    required this.status,
    required this.graduationExtraAllowed,
    required this.studentId,
    required this.universityCode,
    required this.fullName,
    required this.programName,
    required this.earnedCredits,
    required this.programCredits,
    required this.level,
    required this.semesterLabel,
    required this.totalCredits,
    required this.items,
    this.submittedAt,
    this.advisorName,
    this.advisorNote,
    this.coordinatorNote,
    this.gpa,
    this.addDeadline,
    this.maxCredits,
  });

  factory ReviewRequest.fromJson(Map<String, dynamic> json) {
    final semester = Map<String, dynamic>.from(json['semester'] as Map);
    return ReviewRequest(
      requestId: json['request_id'] as int,
      status: RequestStatus.parse(json['status'] as String),
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String).toLocal(),
      advisorName: json['advisor_name'] as String?,
      advisorNote: _note(json['advisor_note']),
      coordinatorNote: _note(json['coordinator_note']),
      graduationExtraAllowed: json['graduation_extra_allowed'] as bool? ?? false,
      studentId: json['student_id'] as String,
      universityCode: json['university_code'] as String,
      fullName: json['full_name'] as String,
      programName: json['program_name'] as String,
      gpa: (json['gpa'] as num?)?.toDouble(),
      earnedCredits: json['earned_credits'] as int? ?? 0,
      programCredits: json['program_credits'] as int? ?? 0,
      level: json['level'] as String? ?? '',
      semesterLabel: '${semester['academic_year']}',
      addDeadline: semester['add_deadline'] == null
          ? null
          : DateTime.parse(semester['add_deadline'] as String),
      totalCredits: json['total_credits'] as int? ?? 0,
      maxCredits: json['max_credits'] as int?,
      items: [
        for (final item in json['items'] as List? ?? const [])
          CartItem.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }

  final int requestId;
  final RequestStatus status;
  final DateTime? submittedAt;
  final String? advisorName;
  final String? advisorNote;
  final String? coordinatorNote;

  /// المرشد سمح بمادة إضافية فوق الحد (مادة 9-ت).
  final bool graduationExtraAllowed;
  final String studentId;
  final String universityCode;
  final String fullName;
  final String programName;
  final double? gpa;
  final int earnedCredits;
  final int programCredits;

  /// المستوى زي ما بيرجع من `student_level` (Freshman...).
  final String level;
  final String semesterLabel;
  final DateTime? addDeadline;
  final int totalCredits;
  final int? maxCredits;
  final List<CartItem> items;

  /// الطلب منتظر قرار المرشد.
  bool get isPending => status == RequestStatus.pendingAdvisor;

  bool get overLimit => maxCredits != null && totalCredits > maxCredits!;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        universityCode.toLowerCase().contains(q) ||
        fullName.toLowerCase().contains(q);
  }

  static String? _note(Object? value) {
    final text = (value as String?)?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
