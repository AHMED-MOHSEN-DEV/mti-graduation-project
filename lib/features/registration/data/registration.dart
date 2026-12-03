import '../../../core/theme/status_style.dart';
import '../../courses/data/offered_section.dart';
import '../../../core/l10n/l10n.dart';

/// مواعيد الترم الحالي.
class SemesterInfo {
  const SemesterInfo({
    required this.academicYear,
    required this.term,
    this.registrationOpens,
    this.addDeadline,
    this.dropDeadline,
    this.withdrawDeadline,
  });

  factory SemesterInfo.fromJson(Map<String, dynamic> json) => SemesterInfo(
        academicYear: json['academic_year'] as String,
        term: json['term'] as String,
        registrationOpens: _date(json['registration_opens']),
        addDeadline: _date(json['add_deadline']),
        dropDeadline: _date(json['drop_deadline']),
        withdrawDeadline: _date(json['withdraw_deadline']),
      );

  final String academicYear;
  final String term;
  final DateTime? registrationOpens;
  final DateTime? addDeadline;
  final DateTime? dropDeadline;
  final DateTime? withdrawDeadline;

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String);
}

enum RequestStatus {
  draft(UiStatus.inCart),
  pendingAssistant(UiStatus.pending),
  pendingAdvisor(UiStatus.pending),
  pendingCoordinator(UiStatus.pending),
  approved(UiStatus.approved),
  rejected(UiStatus.rejected);

  const RequestStatus(this.uiStatus);

  /// الاسم بلغة التطبيق الحالية.
  String get label => switch (this) {
        draft => tr.notSentYet,
        pendingAssistant => tr.waitingForTheAssistant,
        pendingAdvisor => tr.waitingForTheAcademicAdvisor,
        pendingCoordinator => tr.waitingForTheProgramCoordinator,
        approved => tr.approved2,
        rejected => tr.rejected,
      };
  final UiStatus uiStatus;

  static RequestStatus parse(String value) => switch (value) {
        'pending_assistant' => pendingAssistant,
        'pending_advisor' => pendingAdvisor,
        'pending_coordinator' => pendingCoordinator,
        'approved' => approved,
        'rejected' => rejected,
        _ => draft,
      };
}

/// معيد ممكن الطالب يختاره يراجع طلبه (`my_assistants()`).
class AssistantOption {
  const AssistantOption({
    required this.id,
    required this.universityCode,
    required this.fullName,
  });

  factory AssistantOption.fromJson(Map<String, dynamic> json) => AssistantOption(
    id: json['assistant_id'] as String,
    universityCode: json['university_code'] as String,
    fullName: json['full_name'] as String,
  );

  final String id;
  final String universityCode;
  final String fullName;
}

class RegistrationRequest {
  const RegistrationRequest({
    required this.id,
    required this.status,
    this.advisorNote,
    this.coordinatorNote,
    this.graduationExtraAllowed = false,
    this.studentNote,
    this.assistantId,
    this.assistantName,
    this.assistantNote,
  });

  factory RegistrationRequest.fromJson(Map<String, dynamic> json) =>
      RegistrationRequest(
        id: json['id'] as int,
        status: RequestStatus.parse(json['status'] as String),
        advisorNote: _note(json['advisor_note']),
        coordinatorNote: _note(json['coordinator_note']),
        graduationExtraAllowed:
            json['graduation_extra_allowed'] as bool? ?? false,
        studentNote: _note(json['student_note']),
        assistantId: json['assistant_id'] as String?,
        assistantName: json['assistant_name'] as String?,
        assistantNote: _note(json['assistant_note']),
      );

  final int id;
  final RequestStatus status;
  final String? advisorNote;
  final String? coordinatorNote;
  final bool graduationExtraAllowed;

  /// ملاحظة الطالب وقت الإرسال (بتتملى تاني لو هيبعته تاني).
  final String? studentNote;

  /// المعيد اللي اختاره الطالب، وملاحظته (لو رجّعله الطلب).
  final String? assistantId;
  final String? assistantName;
  final String? assistantNote;

  /// المعيد رجّع الطلب للطالب يعدّله.
  bool get returnedByAssistant =>
      status == RequestStatus.draft && assistantNote != null;

  static String? _note(Object? value) {
    final text = (value as String?)?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}

/// مادة في طلب التسجيل.
class CartItem {
  const CartItem({
    required this.enrollmentId,
    required this.status,
    required this.isImprovement,
    required this.sectionId,
    required this.sectionNo,
    required this.code,
    required this.title,
    required this.credits,
    required this.meetings,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        enrollmentId: json['enrollment_id'] as int,
        status: json['status'] as String,
        isImprovement: json['is_improvement'] as bool? ?? false,
        sectionId: json['section_id'] as int,
        sectionNo: json['section_no'] as int,
        code: json['code'] as String,
        title: json['title'] as String,
        credits: json['credits'] as int,
        meetings: Meeting.listFromJson(json['meetings']),
      );

  final int enrollmentId;

  /// `requested` / `enrolled`
  final String status;
  final bool isImprovement;
  final int sectionId;
  final int sectionNo;
  final String code;
  final String title;
  final int credits;
  final List<Meeting> meetings;

  bool get isEnrolled => status == 'enrolled';
  UiStatus get uiStatus => isEnrolled ? UiStatus.approved : UiStatus.inCart;
}

/// نتيجة `my_registration()`.
class Registration {
  const Registration({
    required this.items,
    required this.totalCredits,
    this.semester,
    this.request,
    this.maxCredits,
  });

  factory Registration.fromJson(Map<String, dynamic> json) => Registration(
        semester: json['semester'] == null
            ? null
            : SemesterInfo.fromJson(
                Map<String, dynamic>.from(json['semester'] as Map)),
        request: json['request'] == null
            ? null
            : RegistrationRequest.fromJson(
                Map<String, dynamic>.from(json['request'] as Map)),
        items: [
          for (final item in json['items'] as List? ?? const [])
            CartItem.fromJson(Map<String, dynamic>.from(item as Map)),
        ],
        totalCredits: json['total_credits'] as int? ?? 0,
        maxCredits: json['max_credits'] as int?,
      );

  /// null لو مفيش ترم حالي.
  final SemesterInfo? semester;

  /// null لو الطالب لسه معملش طلب.
  final RegistrationRequest? request;
  final List<CartItem> items;
  final int totalCredits;
  final int? maxCredits;

  /// الطلب اتبعت أو اتعتمد، وأي تعديل هيرجّعه مسودة.
  bool get isSubmitted =>
      request != null &&
      request!.status != RequestStatus.draft &&
      request!.status != RequestStatus.rejected;

  bool get canSubmit =>
      request?.status == RequestStatus.draft && items.isNotEmpty;

  CartItem? itemForSection(int sectionId) {
    for (final item in items) {
      if (item.sectionId == sectionId) return item;
    }
    return null;
  }
}

/// نتيجة `my_academic_summary()` + إجمالي ساعات البرنامج.
class AcademicSummary {
  const AcademicSummary({
    required this.earnedCredits,
    required this.level,
    this.gpa,
    this.programTotalCredits,
  });

  factory AcademicSummary.fromJson(
    Map<String, dynamic> json, {
    int? programTotalCredits,
  }) =>
      AcademicSummary(
        gpa: (json['gpa'] as num?)?.toDouble(),
        earnedCredits: json['earned_credits'] as int? ?? 0,
        level: json['level'] as String? ?? '',
        programTotalCredits: programTotalCredits,
      );

  /// null للطالب الجديد اللي لسه معندوش معدل.
  final double? gpa;
  final int earnedCredits;
  final String level;
  final int? programTotalCredits;
}
