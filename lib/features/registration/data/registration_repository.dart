import 'package:supabase_flutter/supabase_flutter.dart';

import 'registration.dart';

class RegistrationRepository {
  RegistrationRepository(this._client);

  final SupabaseClient _client;

  Future<Registration> fetchRegistration() async {
    final json = await _client.rpc('my_registration');
    return Registration.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<AcademicSummary> fetchAcademicSummary() async {
    final (rows, total) = await (
      _client.rpc('my_academic_summary'),
      _fetchProgramTotalCredits(),
    ).wait;
    final list = rows as List;
    return AcademicSummary.fromJson(
      list.isEmpty
          ? const {}
          : Map<String, dynamic>.from(list.first as Map),
      programTotalCredits: total,
    );
  }

  Future<int?> _fetchProgramTotalCredits() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    final row = await _client
        .from('students')
        .select('programs(total_credits)')
        .eq('id', userId)
        .maybeSingle();
    return (row?['programs'] as Map?)?['total_credits'] as int?;
  }

  // ---------- الكتابة: من خلال الـ RPC بس، وكل واحدة بترجع كود النتيجة ----------

  Future<String> addCourse(int sectionId) =>
      _call('add_course', {'p_section': sectionId});

  Future<String> removeCourse(int enrollmentId) =>
      _call('remove_course', {'p_enrollment': enrollmentId});

  Future<String> joinWaitlist(int sectionId) =>
      _call('join_waitlist', {'p_section': sectionId});

  /// المعيدين اللي الطالب يقدر يختار منهم (فاضية = الطلب بيروح للمرشد على طول).
  Future<List<AssistantOption>> fetchAssistants() async {
    final rows = await _client.rpc('my_assistants') as List;
    return [
      for (final row in rows)
        AssistantOption.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// الملاحظة اختيارية وبتظهر للمعيد والمرشد والمنسق مع الطلب.
  /// [assistantId]: المعيد اللي هيراجع الطلب الأول (مطلوب لو فيه معيدين لبرنامج الطالب).
  Future<String> submitRequest({String? note, String? assistantId}) => _call(
    'submit_request',
    {'p_note': note, 'p_assistant': assistantId},
  );

  Future<String> _call(String fn, [Map<String, dynamic>? params]) async =>
      await _client.rpc(fn, params: params) as String;
}
