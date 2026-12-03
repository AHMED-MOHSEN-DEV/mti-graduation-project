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
    this.studentNote,
    this.notes = const [],
    this.pendingStatus = RequestStatus.pendingAdvisor,
  });

  /// [pendingStatus]: الحالة اللي معناها إن الطلب منتظر قرار اللي بيشوفه
  /// (المرشد `pending_advisor`، المعيد `pending_assistant`).
  factory ReviewRequest.fromJson(
    Map<String, dynamic> json, {
    RequestStatus pendingStatus = RequestStatus.pendingAdvisor,
  }) {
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
      pendingStatus: pendingStatus,
      studentNote: _note(json['student_note']),
      notes: [
        for (final n in json['notes'] as List? ?? const [])
          RequestNote.fromJson(Map<String, dynamic>.from(n as Map)),
      ],
      graduationExtraAllowed:
          json['graduation_extra_allowed'] as bool? ?? false,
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

  /// ملاحظة الطالب وقت الإرسال (اختيارية).
  final String? studentNote;

  /// ملاحظات بتتحسب من الداتابيز (`_request_notes`) عشان المرشد يقرر.
  final List<RequestNote> notes;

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

  final RequestStatus pendingStatus;

  /// الطلب منتظر قرار اللي بيشوفه (المرشد أو المعيد).
  bool get isPending => status == pendingStatus;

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

/// نوع ملاحظة من الملاحظات المحسوبة على الطلب.
enum RequestNoteKind {
  overLimit('over_limit'),
  belowMin('below_min'),
  improvement('improvement'),
  retake('retake'),
  failedNotRegistered('failed_not_registered'),
  skippedCompulsory('skipped_compulsory'),
  lowGpa('low_gpa'),
  warnings('warnings'),
  mayGraduate('may_graduate'),
  assistant('assistant'),
  unknown('');

  const RequestNoteKind(this.dbValue);
  final String dbValue;

  static RequestNoteKind parse(Object? value) =>
      values.firstWhere((k) => k.dbValue == value, orElse: () => unknown);

  /// ملاحظة لازم المرشد ياخد باله منها (مش مجرد معلومة).
  bool get isConcern => switch (this) {
    overLimit ||
    belowMin ||
    failedNotRegistered ||
    skippedCompulsory ||
    lowGpa ||
    warnings => true,
    _ => false,
  };
}

/// ملاحظة محسوبة: `{kind, a, b, codes}` من `_request_notes`.
class RequestNote {
  const RequestNote({
    required this.kind,
    this.a,
    this.b,
    this.codes = const [],
    this.text,
    this.name,
  });

  factory RequestNote.fromJson(Map<String, dynamic> json) => RequestNote(
    kind: RequestNoteKind.parse(json['kind']),
    a: json['a'] as num?,
    b: json['b'] as num?,
    codes: [for (final c in json['codes'] as List? ?? const []) c as String],
    text: json['text'] as String?,
    name: json['name'] as String?,
  );

  final RequestNoteKind kind;
  final num? a;
  final num? b;
  final List<String> codes;

  /// ملاحظة المعيد واسمه (`kind = assistant`).
  final String? text;
  final String? name;
}
