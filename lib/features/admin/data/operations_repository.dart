import 'package:supabase_flutter/supabase_flutter.dart';

import '../../manager/data/catalog_models.dart';
import '../../manager/data/manager_models.dart';
import 'semester_models.dart';

/// الأدمن: الفصول الدراسية والشعب ومواعيدها. الكتابة من خلال functions بتتحقق من كل شيء.
class OperationsRepository {
  OperationsRepository(this._client);

  final SupabaseClient _client;

  Future<List<SemesterRow>> fetchSemesters() async {
    final rows = await _client
        .from('semesters')
        .select()
        .order('starts_on', ascending: false);
    return [for (final row in rows) SemesterRow.fromJson(row)];
  }

  Future<List<InstructorOption>> fetchInstructors() async {
    final rows = await _client
        .from('profiles')
        .select('id, university_code, full_name')
        .eq('role', 'advisor')
        .order('university_code');
    return [for (final row in rows) InstructorOption.fromJson(row)];
  }

  Future<SaveResult> saveSemester({
    int? id,
    required String academicYear,
    required String term,
    required DateTime startsOn,
    required DateTime endsOn,
    required DateTime registrationOpens,
    required DateTime lateRegistrationEnd,
    required DateTime addDeadline,
    required DateTime dropDeadline,
    required DateTime withdrawDeadline,
    required bool isCurrent,
  }) => _save('admin_save_semester', {
    'p_id': id,
    'p_year': academicYear,
    'p_term': term,
    'p_starts_on': isoDate(startsOn),
    'p_ends_on': isoDate(endsOn),
    'p_registration_opens': isoDate(registrationOpens),
    'p_late_registration_end': isoDate(lateRegistrationEnd),
    'p_add_deadline': isoDate(addDeadline),
    'p_drop_deadline': isoDate(dropDeadline),
    'p_withdraw_deadline': isoDate(withdrawDeadline),
    'p_is_current': isCurrent,
  });

  Future<String> deleteSemester(int id) async =>
      await _client.rpc('admin_delete_semester', params: {'p_id': id})
          as String;

  Future<SaveResult> saveSection({
    int? id,
    required int semesterId,
    required int courseId,
    required int sectionNo,
    required int capacity,
    String? instructorId,
  }) => _save('admin_save_section', {
    'p_id': id,
    'p_semester': semesterId,
    'p_course': courseId,
    'p_section_no': sectionNo,
    'p_capacity': capacity,
    'p_instructor': instructorId,
  });

  Future<String> deleteSection(int id) async =>
      await _client.rpc('admin_delete_section', params: {'p_id': id}) as String;

  /// بيستبدل كل مواعيد الشعبة بالقايمة دي.
  Future<String> setSectionMeetings(
    int sectionId,
    List<MeetingInput> meetings,
  ) async =>
      await _client.rpc(
            'admin_set_section_meetings',
            params: {
              'p_section': sectionId,
              'p_meetings': [for (final m in meetings) m.toJson()],
            },
          )
          as String;

  /// تعديل ميعاد واحد من الجدول (بيتحدد بشعبته ويومه ووقت بدايته): المادة ([courseId] = null نفس المادة)
  /// والمعاد الجديد. من غير تحذيرات بيتحفظ على طول، ومعاها بيستنى [force].
  /// [shared]: شعب المجموعات التانية اللي فيها نفس المحاضرة المشتركة، وبتتعدل معاها مرة واحدة.
  Future<MeetingEditResult> editMeeting({
    required int sectionId,
    required int day,
    required String start,
    int? courseId,
    required MeetingInput meeting,
    bool force = false,
    List<int> shared = const [],
  }) async {
    final json = await _client.rpc(
      'admin_edit_meeting',
      params: {
        'p_section': sectionId,
        'p_day': day,
        'p_start': start,
        'p_course': courseId,
        'p_meeting': meeting.toJson(),
        'p_force': force,
        if (shared.isNotEmpty) 'p_shared': shared,
      },
    );
    return MeetingEditResult.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<List<CourseEquivalent>> fetchCourseEquivalents() async {
    final rows = await _client.rpc('admin_course_equivalents') as List;
    return [
      for (final r in rows)
        CourseEquivalent.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
  }

  Future<List<CourseEquivalent>> fetchEquivalenceSuggestions() async {
    final rows = await _client.rpc('admin_equivalence_suggestions') as List;
    return [
      for (final r in rows)
        CourseEquivalent.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
  }

  /// [taughtWith] = null بيشيل الربط.
  Future<String> setCourseEquivalent(int courseId, int? taughtWith) async =>
      await _client.rpc(
            'admin_set_course_equivalent',
            params: {'p_course': courseId, 'p_taught_with': taughtWith},
          )
          as String;

  /// جدول المحاضرات والسكاشن من Excel: فحص ([dryRun]) ثم تطبيق، كله أو ولا حاجة.
  Future<ImportReport> importTimetable(
    int semesterId,
    List<Map<String, String>> rows, {
    required bool dryRun,
    bool skipUnknown = false,
  }) async {
    final json = await _client.rpc(
      'admin_import_timetable',
      params: {
        'p_semester': semesterId,
        'p_rows': rows,
        'p_dry_run': dryRun,
        'p_skip_unknown': skipUnknown,
      },
    );
    return ImportReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<SaveResult> _save(String fn, Map<String, dynamic> params) async {
    final rows = await _client.rpc(fn, params: params) as List;
    final row = Map<String, dynamic>.from(rows.first as Map);
    return SaveResult(
      result: row['result'] as String,
      id: row['saved_id'] as int?,
    );
  }
}
