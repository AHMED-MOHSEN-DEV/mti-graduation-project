import 'package:supabase_flutter/supabase_flutter.dart';

import 'teaching_models.dart';

/// عضو هيئة التدريس بيشوف شعبه بس، وبيرصد درجات الطلاب المسجلين فيها.
/// الداتابيز هي اللي بتتأكد إن الشعبة بتاعته وإن الطالب مسجل فيها.
class TeachingRepository {
  TeachingRepository(this._client);

  final SupabaseClient _client;

  Future<List<TeachingSection>> fetchSections() async {
    final rows = await _client.rpc('instructor_sections') as List;
    return [
      for (final row in rows)
        TeachingSection.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  Future<List<RosterStudent>> fetchRoster(int sectionId) async {
    final rows = await _client
        .rpc('instructor_roster', params: {'p_section': sectionId}) as List;
    return [
      for (final row in rows)
        RosterStudent.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// التقديرات اللي ينفع المدرس يرصدها (من جدول التقديرات، من غير W اللي بيحجزها النظام للانسحاب).
  Future<List<String>> fetchGradeLetters() async {
    final rows = await _client
        .from('grade_scale')
        .select('letter')
        .neq('letter', 'W')
        .order('points', ascending: false, nullsFirst: false)
        .order('min_percent', ascending: false, nullsFirst: false);
    return [for (final row in rows) row['letter'] as String];
  }

  /// [grade] = null بيمسح الدرجة. بترجع كود النتيجة من الداتابيز.
  Future<String> setGrade(int sectionId, String studentId, String? grade) async =>
      await _client.rpc('instructor_set_grade', params: {
        'p_section': sectionId,
        'p_student': studentId,
        'p_grade': grade,
      }) as String;
}
