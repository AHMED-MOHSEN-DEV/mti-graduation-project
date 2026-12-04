import '../../courses/data/offered_section.dart';

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String isoDate(DateTime d) => _iso(d);

/// فصل دراسي بكل مواعيده (صف من `semesters`).
class SemesterRow {
  const SemesterRow({
    required this.id,
    required this.academicYear,
    required this.term,
    required this.startsOn,
    required this.endsOn,
    required this.registrationOpens,
    required this.lateRegistrationEnd,
    required this.addDeadline,
    required this.dropDeadline,
    required this.withdrawDeadline,
    required this.isCurrent,
  });

  factory SemesterRow.fromJson(Map<String, dynamic> json) {
    DateTime d(String k) => DateTime.parse(json[k] as String);
    return SemesterRow(
      id: json['id'] as int,
      academicYear: json['academic_year'] as String,
      term: json['term'] as String,
      startsOn: d('starts_on'),
      endsOn: d('ends_on'),
      registrationOpens: d('registration_opens'),
      lateRegistrationEnd: d('late_registration_end'),
      addDeadline: d('add_deadline'),
      dropDeadline: d('drop_deadline'),
      withdrawDeadline: d('withdraw_deadline'),
      isCurrent: json['is_current'] as bool? ?? false,
    );
  }

  final int id;
  final String academicYear;

  /// `fall` / `spring` / `summer`
  final String term;
  final DateTime startsOn;
  final DateTime endsOn;
  final DateTime registrationOpens;
  final DateTime lateRegistrationEnd;
  final DateTime addDeadline;
  final DateTime dropDeadline;
  final DateTime withdrawDeadline;
  final bool isCurrent;
}

/// مواعيد مقترحة للفصل من تاريخ بدايته (مواد 7 و 13 و 14 في لائحة 2007):
/// فتح التسجيل قبل البداية بـ 3 أسابيع (أسبوع للربيع والصيف)، الإضافة أسبوع (3 أيام للصيف)،
/// الحذف لآخر الأسبوع التاني (الأول للصيف)، الانسحاب 10 أسابيع (5 للصيف)، والنهاية 18 أسبوع (8 للصيف).
/// دي اقتراح يتعدل، والتحقق الحقيقي في الداتابيز.
({
  DateTime registrationOpens,
  DateTime lateRegistrationEnd,
  DateTime addDeadline,
  DateTime dropDeadline,
  DateTime withdrawDeadline,
  DateTime endsOn,
})
suggestedSemesterDates(String term, DateTime start) {
  final summer = term == 'summer';
  final opensBefore = term == 'fall' ? 21 : 7;
  return (
    registrationOpens: _plus(start, -opensBefore),
    lateRegistrationEnd: start,
    addDeadline: _plus(start, summer ? 2 : 6),
    dropDeadline: _plus(start, summer ? 6 : 13),
    withdrawDeadline: _plus(start, summer ? 34 : 69),
    endsOn: _plus(start, (summer ? 8 : 18) * 7),
  );
}

/// مدرس يتعين على شعبة.
class InstructorOption {
  const InstructorOption({
    required this.id,
    required this.universityCode,
    required this.fullName,
  });

  factory InstructorOption.fromJson(Map<String, dynamic> json) =>
      InstructorOption(
        id: json['id'] as String,
        universityCode: json['university_code'] as String,
        fullName: json['full_name'] as String,
      );

  final String id;
  final String universityCode;
  final String fullName;
}

/// ميعاد في شعبة وهو بيتعدل: يوم (0 = الأحد) ووقت بداية ونهاية "HH:mm" ونوع وقاعة.
class MeetingInput {
  const MeetingInput({
    required this.day,
    required this.start,
    required this.end,
    this.kind = 'lecture',
    this.room = '',
    this.staff = '',
  });

  factory MeetingInput.fromMeeting(Meeting m) => MeetingInput(
    day: m.day,
    start: m.start,
    end: m.end,
    kind: m.kind,
    room: m.room ?? '',
    staff: m.staff ?? '',
  );

  final int day;
  final String start;
  final String end;
  final String kind;
  final String room;

  /// اسم المحاضر زي ما هو في جدول الكلية (نص).
  final String staff;

  Map<String, dynamic> toJson() => {
    'day': day,
    'start': start,
    'end': end,
    'kind': kind,
    'room': room,
    if (staff.isNotEmpty) 'staff': staff,
  };

  /// "HH:mm" صالحة (00:00 → 23:59).
  static bool validTime(String value) =>
      RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value.trim());
}

/// معادلة مواد: [code] (مادة لائحة قديمة غالبًا) بتحضر مع شعب [withCode] في الجدول.
/// نفس الشكل للربط الموجود ([linkedSections] = شعبها المربوطة في الفصل الحالي) وللاقتراحات ([score]).
class CourseEquivalent {
  const CourseEquivalent({
    required this.courseId,
    required this.code,
    required this.title,
    required this.taughtWith,
    required this.withCode,
    required this.withTitle,
    this.regulations,
    this.withRegulations,
    this.linkedSections = 0,
    this.score,
  });

  factory CourseEquivalent.fromJson(Map<String, dynamic> json) => CourseEquivalent(
        courseId: json['course_id'] as int,
        code: json['code'] as String,
        title: json['title'] as String,
        regulations: json['regulations'] as String?,
        taughtWith: json['taught_with'] as int,
        withCode: json['with_code'] as String,
        withTitle: json['with_title'] as String,
        withRegulations: json['with_regulations'] as String?,
        linkedSections: (json['linked_sections'] as num?)?.toInt() ?? 0,
        score: (json['score'] as num?)?.toDouble(),
      );

  final int courseId;
  final String code;
  final String title;
  final String? regulations;
  final int taughtWith;
  final String withCode;
  final String withTitle;
  final String? withRegulations;
  final int linkedSections;
  final double? score;
}

/// تحذير من تعديل ميعاد ([MeetingEditResult]): النوع والمواد والعدد.
class MeetingWarning {
  const MeetingWarning({required this.kind, this.codes = const [], this.count});

  factory MeetingWarning.fromJson(Map<String, dynamic> json) => MeetingWarning(
    kind: json['kind'] as String,
    codes: [for (final c in json['codes'] as List? ?? const []) c as String],
    count: json['a'] as int?,
  );

  /// group_conflict / staff_busy / students_clash / source_has_students
  final String kind;
  final List<String> codes;
  final int? count;
}

/// نتيجة admin_edit_meeting: [result] = 'ok' أو كود رفض، و[applied] = اتحفظ ولا مستني تأكيد التحذيرات.
class MeetingEditResult {
  const MeetingEditResult({
    required this.result,
    this.applied = false,
    this.warnings = const [],
    this.codes = const [],
  });

  factory MeetingEditResult.fromJson(Map<String, dynamic> json) =>
      MeetingEditResult(
        result: json['result'] as String,
        applied: json['applied'] as bool? ?? false,
        warnings: [
          for (final w in json['warnings'] as List? ?? const [])
            MeetingWarning.fromJson(Map<String, dynamic>.from(w as Map)),
        ],
        codes: [
          for (final c in json['codes'] as List? ?? const []) c as String,
        ],
      );

  final String result;
  final bool applied;
  final List<MeetingWarning> warnings;

  /// المواد اللي واخدة القاعة أو المدرس (مع room_conflict / instructor_conflict).
  final List<String> codes;
}

/// إضافة أيام بحساب التقويم مش بالساعات، عشان تغيير التوقيت الصيفي ميخليش اليوم يتأخر أو يتقدم.
DateTime _plus(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);
