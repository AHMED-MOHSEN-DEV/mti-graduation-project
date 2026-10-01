import 'package:supabase_flutter/supabase_flutter.dart';

import 'prerequisite_models.dart';

class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;

  /// كل المواد ومعاها متطلباتها والمواد اللي بتفتحها.
  Future<List<CoursePrerequisites>> fetchPrerequisiteMap() async {
    final rows = await _client.rpc('admin_prerequisite_map') as List;
    return [
      for (final row in rows)
        CoursePrerequisites.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// كل المواد، ومع كل واحدة هل تنفع تبقى متطلب للمادة دي.
  Future<List<PrerequisiteCandidate>> fetchCandidates(int courseId) async {
    final rows = await _client.rpc('admin_prerequisite_candidates',
        params: {'p_course': courseId}) as List;
    return [
      for (final row in rows)
        PrerequisiteCandidate.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// تقديرات النجاح من جدول التقديرات، من الأعلى للأقل.
  Future<List<String>> fetchPassingGrades() async {
    final rows = await _client
        .from('grade_scale')
        .select('letter')
        .eq('is_passing', true)
        .not('points', 'is', null)
        .order('points', ascending: false);
    return [for (final row in rows) row['letter'] as String];
  }

  // ---------- الكتابة: من خلال الـ RPC بس، وكل واحدة بترجع كود النتيجة ----------

  Future<String> addPrerequisite(
          int courseId, int prerequisiteId, String minGrade) =>
      _call('admin_add_prerequisite', {
        'p_course': courseId,
        'p_prerequisite': prerequisiteId,
        'p_min_grade': minGrade,
      });

  Future<String> updatePrerequisiteGrade(
          int courseId, int prerequisiteId, String minGrade) =>
      _call('admin_update_prerequisite_grade', {
        'p_course': courseId,
        'p_prerequisite': prerequisiteId,
        'p_min_grade': minGrade,
      });

  Future<String> removePrerequisite(int courseId, int prerequisiteId) =>
      _call('admin_remove_prerequisite', {
        'p_course': courseId,
        'p_prerequisite': prerequisiteId,
      });

  Future<String> _call(String fn, Map<String, dynamic> params) async =>
      await _client.rpc(fn, params: params) as String;
}
