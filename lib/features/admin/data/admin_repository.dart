import 'package:supabase_flutter/supabase_flutter.dart';

import '../../courses/data/plan_course.dart';
import 'grade_models.dart';
import 'prerequisite_models.dart';

class AdminRepository {
  AdminRepository(this._client);

  final SupabaseClient _client;

  /// كل المواد ومعاها متطلباتها والمواد اللي بتفتحها.
  /// [programId] = null: كل المواد. غير كده: مواد خطة البرنامج ده بس، بمكانها فيه.
  Future<List<CoursePrerequisites>> fetchPrerequisiteMap({
    int? programId,
  }) async {
    final rows =
        await (programId == null
                ? _client.rpc('admin_prerequisite_map')
                : _client.rpc(
                    'admin_prerequisite_map',
                    params: {'p_program': programId},
                  ))
            as List;
    return [
      for (final row in rows)
        CoursePrerequisites.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// كل المواد، ومع كل واحدة هل تنفع تبقى متطلب للمادة دي.
  /// [programId]: البرنامج اللي المتطلب هيتضاف له (الدائرة بتتحسب جوه البرنامج ده).
  Future<List<PrerequisiteCandidate>> fetchCandidates(
    int courseId, {
    int? programId,
  }) async {
    final rows =
        await _client.rpc(
              'admin_prerequisite_candidates',
              params: {'p_course': courseId, 'p_program': ?programId},
            )
            as List;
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
        .order('points', ascending: false)
        .order('min_percent', ascending: false, nullsFirst: false);
    return [for (final row in rows) row['letter'] as String];
  }

  /// كل الطلاب ومع كل واحد ملخصه الأكاديمي.
  Future<List<AdminStudent>> fetchStudents() async {
    final rows = await _client.rpc('admin_list_students') as List;
    return [
      for (final row in rows)
        AdminStudent.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// خطة طالب معين: كل مواد برنامجه ومع كل مادة درجاته فيها.
  Future<List<PlanCourse>> fetchStudentPlan(String studentId) async {
    final rows =
        await _client.rpc(
              'admin_student_plan',
              params: {'p_student': studentId},
            )
            as List;
    return [
      for (final row in rows)
        PlanCourse.fromJson(Map<String, dynamic>.from(row as Map)),
    ];
  }

  /// الفصول الدراسية، من الأحدث للأقدم.
  Future<List<SemesterOption>> fetchSemesters() async {
    final rows = await _client
        .from('semesters')
        .select('id, academic_year, term, is_current')
        .order('starts_on', ascending: false);
    return [for (final row in rows) SemesterOption.fromJson(row)];
  }

  /// كل التقديرات في جدول التقديرات، من الأعلى للأقل.
  Future<List<String>> fetchAllGrades() async {
    final rows = await _client
        .from('grade_scale')
        .select('letter')
        .order('points', ascending: false, nullsFirst: false)
        .order('min_percent', ascending: false, nullsFirst: false);
    return [for (final row in rows) row['letter'] as String];
  }

  // ---------- الكتابة: من خلال الـ RPC بس، وكل واحدة بترجع كود النتيجة ----------

  Future<String> setGrade(
    String studentId,
    int courseId,
    int semesterId,
    String grade,
  ) => _call('admin_set_grade', {
    'p_student': studentId,
    'p_course': courseId,
    'p_semester': semesterId,
    'p_grade': grade,
  });

  Future<String> deleteGrade(String studentId, int courseId, int semesterId) =>
      _call('admin_delete_grade', {
        'p_student': studentId,
        'p_course': courseId,
        'p_semester': semesterId,
      });

  /// درجات فصل كامل مرة واحدة ([grades]: المادة ← التقدير).
  Future<SemesterGradesResult> setSemesterGrades(
    String studentId,
    int semesterId,
    Map<int, String> grades,
  ) async {
    final json = await _client.rpc(
      'admin_set_semester_grades',
      params: {
        'p_student': studentId,
        'p_semester': semesterId,
        'p_grades': [
          for (final e in grades.entries)
            {'course_id': e.key, 'grade': e.value},
        ],
      },
    );
    return SemesterGradesResult.fromJson(
      Map<String, dynamic>.from(json as Map),
    );
  }

  // المتطلبات تبع برنامج ([programId])، لأن نفس المادة ممكن متطلباتها تختلف من برنامج للتاني.
  Future<String> addPrerequisite(
    int courseId,
    int prerequisiteId,
    String minGrade, {
    int? programId,
  }) => _call('admin_add_prerequisite', {
    'p_course': courseId,
    'p_prerequisite': prerequisiteId,
    'p_min_grade': minGrade,
    'p_program': ?programId,
  });

  Future<String> updatePrerequisiteGrade(
    int courseId,
    int prerequisiteId,
    String minGrade, {
    int? programId,
  }) => _call('admin_update_prerequisite_grade', {
    'p_course': courseId,
    'p_prerequisite': prerequisiteId,
    'p_min_grade': minGrade,
    'p_program': ?programId,
  });

  Future<String> removePrerequisite(
    int courseId,
    int prerequisiteId, {
    int? programId,
  }) => _call('admin_remove_prerequisite', {
    'p_course': courseId,
    'p_prerequisite': prerequisiteId,
    'p_program': ?programId,
  });

  Future<String> _call(String fn, Map<String, dynamic> params) async =>
      await _client.rpc(fn, params: params) as String;
}
