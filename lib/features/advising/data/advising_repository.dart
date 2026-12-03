import '../../registration/data/registration.dart';
import '../../registration/data/review_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../courses/data/plan_course.dart';
import 'advising_models.dart';

/// المرشد بيقرا طلاب وطلبات هو مسؤول عنهم بس، والقرار بيمشي من `advisor_decide`.
/// المعيد ([assistant]) بيقرا `assistant_requests` وقراره `assistant_decide`.
class AdvisingRepository {
  AdvisingRepository(this._client, {this.assistant = false});

  final SupabaseClient _client;
  final bool assistant;

  Future<List<ReviewRequest>> fetchRequests() async {
    final rows =
        await _client.rpc(assistant ? 'assistant_requests' : 'advisor_requests')
            as List;
    return [
      for (final row in rows)
        ReviewRequest.fromJson(
          Map<String, dynamic>.from(row as Map),
          pendingStatus: assistant
              ? RequestStatus.pendingAssistant
              : RequestStatus.pendingAdvisor,
        ),
    ];
  }

  Future<List<AdvisedStudent>> fetchStudents() async {
    final rows = await _client.rpc('advisor_students') as List;
    return [
      for (final row in rows)
        AdvisedStudent.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// خطة طالب من طلاب المرشد (الداتابيز بترفض أي طالب تاني).
  Future<List<PlanCourse>> fetchStudentPlan(String studentId) async {
    final rows = await _client
        .rpc('admin_student_plan', params: {'p_student': studentId}) as List;
    return [
      for (final row in rows)
        PlanCourse.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  // ---------- القرارات: كود النتيجة من الداتابيز ----------

  /// المرشد: موافقة/رفض. المعيد: [approve] = يبعته للمرشد، غير كده يرجّعه للطالب.
  Future<String> decide(int requestId, {required bool approve, String? note}) async =>
      await _client.rpc(
        assistant ? 'assistant_decide' : 'advisor_decide',
        params: {
          'p_request': requestId,
          assistant ? 'p_forward' : 'p_approve': approve,
          'p_note': note,
        },
      ) as String;

  Future<String> allowGraduationExtra(int requestId) async =>
      await _client.rpc('allow_graduation_extra',
          params: {'p_request': requestId}) as String;
}
