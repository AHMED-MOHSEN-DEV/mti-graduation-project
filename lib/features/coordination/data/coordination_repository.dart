import 'package:supabase_flutter/supabase_flutter.dart';

import '../../admin/data/grade_models.dart';
import '../../courses/data/plan_course.dart';
import '../../registration/data/review_request.dart';
import 'coordination_models.dart';

/// منسق البرنامج والأدمن: طلبات الاعتماد النهائي، ونظرة عامة، والشعب، والإنذارات، والطلاب.
/// القراءة من functions بتتحقق من الدور، والقرار من `coordinator_decide`.
class CoordinationRepository {
  CoordinationRepository(this._client);

  final SupabaseClient _client;

  Future<List<ReviewRequest>> fetchRequests() async {
    final rows = await _client.rpc('coordinator_requests') as List;
    return [
      for (final row in rows)
        ReviewRequest.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<StaffOverview> fetchOverview() async {
    final json = await _client.rpc('staff_overview');
    return StaffOverview.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// [semesterId] = null → الفصل الحالي.
  Future<List<StaffSection>> fetchSections({int? semesterId}) async {
    final rows = await _client
        .rpc('staff_sections', params: {'p_semester': semesterId}) as List;
    return [
      for (final row in rows)
        StaffSection.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<List<StaffWarning>> fetchWarnings({int? semesterId}) async {
    final rows = await _client
        .rpc('staff_warnings', params: {'p_semester': semesterId}) as List;
    return [
      for (final row in rows)
        StaffWarning.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<List<AdminStudent>> fetchStudents() async {
    final rows = await _client.rpc('admin_list_students') as List;
    return [
      for (final row in rows)
        AdminStudent.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<List<PlanCourse>> fetchStudentPlan(String studentId) async {
    final rows = await _client
        .rpc('admin_student_plan', params: {'p_student': studentId}) as List;
    return [
      for (final row in rows)
        PlanCourse.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  // ---------- القرارات: كود النتيجة من الداتابيز ----------

  Future<String> decide(int requestId, {required bool approve, String? note}) async =>
      await _client.rpc('coordinator_decide', params: {
        'p_request': requestId,
        'p_approve': approve,
        'p_note': note,
      }) as String;

  /// الكنترول بس: التسجيل المعتمد نهائيًا في الفصل (null = الحالي)، صف لكل مادة، لسيرفر الجامعة.
  Future<List<Map<String, dynamic>>> fetchRegistrationExport({int? semesterId}) async {
    final rows = await _client.rpc('admin_export_registrations',
        params: {'p_semester': semesterId}) as List;
    return [for (final r in rows) Map<String, dynamic>.from(r as Map)];
  }

  /// الأدمن بس: بيسجل إنذارات الفصل (معدل فصلي أقل من 2.0). بترجع عدد الجديد.
  Future<int> recordWarnings(int semesterId) async =>
      await _client.rpc('record_semester_warnings',
          params: {'p_semester': semesterId}) as int;
}
