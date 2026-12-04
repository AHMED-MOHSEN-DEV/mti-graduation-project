import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/l10n/l10n.dart';

/// ميعاد واحد لسكشن: `{day, start, end, kind, room}`.
class Meeting {
  const Meeting({
    required this.day,
    required this.start,
    required this.end,
    required this.kind,
    this.room,
    this.staff,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) => Meeting(
    day: json['day'] as int,
    start: json['start'] as String,
    end: json['end'] as String,
    kind: json['kind'] as String,
    room: json['room'] as String?,
    staff: json['staff'] as String?,
  );

  /// 0 = الأحد
  final int day;
  final String start;
  final String end;
  final String kind;
  final String? room;

  /// اللي بيدّي الميعاد (دكتور أو معيدين)، من جدول الكلية.
  final String? staff;

  static List<Meeting> listFromJson(Object? json) => [
    for (final m in json as List? ?? const [])
      Meeting.fromJson(Map<String, dynamic>.from(m as Map)),
  ];

  /// مثال: "الأحد 09:00–10:40 · محاضرة · A101"
  String get label => [
    '${dayName(day)} $start–$end',
    meetingKindLabel(kind),
    if (room != null && room!.isNotEmpty) room!,
    if (staff != null && staff!.isNotEmpty) staff!,
  ].join(' · ');
}

class Prerequisite {
  const Prerequisite({
    required this.code,
    required this.title,
    required this.passed,
  });

  factory Prerequisite.fromJson(Map<String, dynamic> json) => Prerequisite(
    code: json['code'] as String,
    title: json['title'] as String,
    passed: json['passed'] as bool? ?? false,
  );

  final String code;
  final String title;
  final bool passed;
}

/// صف من `my_offered_sections()`.
class OfferedSection {
  const OfferedSection({
    required this.sectionId,
    required this.courseId,
    required this.code,
    required this.title,
    required this.credits,
    required this.kind,
    required this.phase,
    required this.requirement,
    required this.sectionNo,
    required this.capacity,
    required this.enrolledCount,
    required this.alreadyPassed,
    required this.onWaitlist,
    required this.meetings,
    required this.prerequisites,
    this.electiveGroup,
    this.myStatus,
    this.eligibility,
    this.planYear,
    this.planTerm,
    this.groupName,
    this.conflictsWith = const [],
  });

  factory OfferedSection.fromJson(Map<String, dynamic> json) => OfferedSection(
    planYear: json['plan_year'] as int?,
    planTerm: json['plan_term'] as int?,
    sectionId: json['section_id'] as int,
    courseId: json['course_id'] as int,
    code: json['code'] as String,
    title: json['title'] as String,
    credits: json['credits'] as int,
    kind: json['kind'] as String,
    phase: json['phase'] as String,
    requirement: json['requirement'] as String,
    electiveGroup: json['elective_group'] as String?,
    sectionNo: json['section_no'] as int,
    capacity: json['capacity'] as int,
    enrolledCount: json['enrolled_count'] as int,
    alreadyPassed: json['already_passed'] as bool? ?? false,
    myStatus: json['my_status'] as String?,
    onWaitlist: json['on_waitlist'] as bool? ?? false,
    eligibility: json['eligibility'] as String?,
    meetings: Meeting.listFromJson(json['meetings']),
    prerequisites: [
      for (final p in json['prerequisites'] as List? ?? const [])
        Prerequisite.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
    groupName: json['group_name'] as String?,
    conflictsWith: [
      for (final c in json['conflicts_with'] as List? ?? const []) c as String,
    ],
  );

  final int sectionId;
  final int courseId;
  final String code;
  final String title;
  final int credits;
  final String kind;
  final String phase;
  final String requirement;
  final String? electiveGroup;

  /// مكان المادة في الخطة: السنة (0 = إعدادي) والترم (1 / 2)، أو null.
  final int? planYear;
  final int? planTerm;
  final int sectionNo;
  final int capacity;
  final int enrolledCount;

  /// لو true يبقى التسجيل تحسين.
  final bool alreadyPassed;

  /// `requested` (مختارة) / `enrolled` (معتمد) / null
  final String? myStatus;
  final bool onWaitlist;

  /// null = يقدر يسجل، غير كده كود السبب من الداتابيز.
  final String? eligibility;
  final List<Meeting> meetings;
  final List<Prerequisite> prerequisites;

  /// المجموعة في جدول الكلية (زي "Communication Phase 3-D").
  final String? groupName;

  /// أكواد المواد اللي في طلب الطالب ومواعيدها متداخلة مع الشعبة دي (من الداتابيز).
  final List<String> conflictsWith;

  /// الشعبة دي بتتعارض مع حاجة في طلبه (حتى لو فيه سبب تاني بيمنع الإضافة).
  bool get hasConflict => !isMine && conflictsWith.isNotEmpty;

  int get remainingSeats => (capacity - enrolledCount).clamp(0, capacity);

  bool get isMine => myStatus != null;
  bool get canAdd => !isMine && eligibility == null;
  bool get isFull => eligibility == 'section_full';

  /// حالة العرض، من القيم الراجعة من الداتابيز زي ما هي (مفيش قواعد هنا).
  UiStatus get uiStatus {
    if (myStatus == 'enrolled') return UiStatus.approved;
    if (myStatus == 'requested') return UiStatus.inCart;
    return switch (eligibility) {
      null when hasConflict => UiStatus.warning,
      null => UiStatus.available,
      'section_full' || 'time_conflict' => UiStatus.warning,
      _ => UiStatus.locked,
    };
  }

  /// نص الـ badge: للحالات البرتقالي بنوضح هي ممتلئة ولا تعارض.
  String get statusLabel => switch (eligibility) {
    'section_full' when !isMine => tr.full,
    'time_conflict' when !isMine => tr.conflict,
    null when hasConflict => tr.conflict,
    _ => uiStatus.label,
  };

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    // "math101" يطابق "MATH 101"
    final compact = q.replaceAll(' ', '');
    return code.toLowerCase().replaceAll(' ', '').contains(compact) ||
        title.toLowerCase().contains(q);
  }
}
