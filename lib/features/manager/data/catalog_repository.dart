import 'package:supabase_flutter/supabase_flutter.dart';

import 'catalog_models.dart';
import 'manager_models.dart';

/// اللوائح والبرامج والمواد والخطط. القراءة من الجداول (مفتوحة لأي مستخدم مسجل)،
/// والكتابة من خلال `sm_*` functions لمسئول النظام بس، والتحقق في الداتابيز.
class CatalogRepository {
  CatalogRepository(this._client);

  final SupabaseClient _client;

  Future<List<Regulation>> fetchRegulations() async {
    final rows = await _client.from('regulations').select().order('code');
    return [for (final row in rows) Regulation.fromJson(row)];
  }

  Future<List<ProgramOption>> fetchPrograms() async {
    final rows = await _client.from('programs').select().order('code');
    return [for (final row in rows) ProgramOption.fromJson(row)];
  }

  Future<List<Department>> fetchDepartments() async {
    final rows = await _client.from('departments').select().order('code');
    return [for (final row in rows) Department.fromJson(row)];
  }

  Future<SaveResult> saveDepartment({
    int? id,
    required String code,
    required String nameAr,
    required String nameEn,
  }) => _save('sm_save_department', {
    'p_id': id,
    'p_code': code,
    'p_name_ar': nameAr,
    'p_name_en': nameEn,
  });

  Future<String> deleteDepartment(int id) =>
      _call('sm_delete_department', {'p_id': id});

  Future<String> setProgramDepartment(int programId, int? departmentId) =>
      _call('sm_set_program_department', {
        'p_program': programId,
        'p_department': departmentId,
      });

  Future<List<CourseInfo>> fetchCourses() async {
    final rows = await _client.from('courses').select().order('code');
    return [for (final row in rows) CourseInfo.fromJson(row)];
  }

  Future<List<ElectiveGroup>> fetchGroups(int programId) async {
    final rows = await _client
        .from('elective_groups')
        .select()
        .eq('program_id', programId)
        .order('code');
    return [for (final row in rows) ElectiveGroup.fromJson(row)];
  }

  Future<List<PlanEntry>> fetchPlan(int programId) async {
    final rows = await _client
        .from('program_courses')
        .select('*, courses(*), elective_groups(name)')
        .eq('program_id', programId);
    return [for (final row in rows) PlanEntry.fromJson(row)];
  }

  /// أكواد البرامج اللي المادة في خطتها.
  Future<List<String>> fetchCoursePrograms(int courseId) async {
    final rows = await _client
        .from('program_courses')
        .select('programs(code)')
        .eq('course_id', courseId);
    return [for (final row in rows) (row['programs'] as Map)['code'] as String]
      ..sort();
  }

  // ---------- الكتابة: كل واحدة بترجع كود النتيجة ----------

  Future<SaveResult> saveRegulation({
    int? id,
    required String code,
    required String nameAr,
    String? nameEn,
    int? year,
    required int maxDefault,
    required int maxHigh,
    required double threshold,
    required int maxSummer,
    int? maxLow,
    double lowThreshold = 2.0,
    int? maxSummerLow,
    double? warningThreshold,
    List<int>? levelThresholds,
  }) => _save('sm_save_regulation', {
    'p_id': id,
    'p_code': code,
    'p_name_ar': nameAr,
    'p_name_en': nameEn,
    'p_year': year,
    'p_max_default': maxDefault,
    'p_max_high': maxHigh,
    'p_threshold': threshold,
    'p_max_summer': maxSummer,
    'p_max_low': maxLow,
    'p_low_threshold': lowThreshold,
    'p_max_summer_low': maxSummerLow,
    'p_warning_threshold': warningThreshold,
    'p_level_thresholds': levelThresholds,
  });

  /// قواعد التقديرات في اللائحة. [gradeLetters] = null يعني كل جدول التقديرات.
  Future<String> setRegulationGrading(
    int id, {
    List<String>? gradeLetters,
    String? retakeMaxGrade,
    int? maxImprovements,
  }) => _call('sm_set_regulation_grading', {
    'p_id': id,
    'p_grade_letters': gradeLetters,
    'p_retake_max_grade': retakeMaxGrade,
    'p_max_improvements': maxImprovements,
  });

  /// نظام الدراسة وعدد مواد اللائحة.
  Future<String> setRegulationProfile(
    int id, {
    required String studySystem,
    int? courseCount,
  }) => _call('sm_set_regulation_profile', {
    'p_id': id,
    'p_system': studySystem,
    'p_course_count': courseCount,
  });

  Future<String> deleteRegulation(int id) =>
      _call('sm_delete_regulation', {'p_id': id});

  /// نشر اللائحة (بتظهر لطلابها) أو إخفاؤها.
  Future<String> setRegulationPublished(int id, bool published) => _call(
    'sm_set_regulation_published',
    {'p_id': id, 'p_published': published},
  );

  /// لائحة + برنامج + ورقة الخطة في خطوة واحدة. [dryRun] بيفحص من غير ما يضيف حاجة.
  Future<ImportReport> createRegulationPackage({
    required Map<String, dynamic> regulation,
    required Map<String, dynamic> program,
    required List<Map<String, String>> rows,
    required bool dryRun,
  }) async {
    final json = await _client.rpc(
      'sm_create_regulation_package',
      params: {
        'p_regulation': regulation,
        'p_program': program,
        'p_rows': rows,
        'p_dry_run': dryRun,
      },
    );
    return ImportReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  /// برنامج + ورقة خطته تحت لائحة موجودة (اللائحة بتضم أكتر من برنامج).
  Future<ImportReport> addProgramPackage({
    required int regulationId,
    required Map<String, dynamic> program,
    required List<Map<String, String>> rows,
    required bool dryRun,
  }) async {
    final json = await _client.rpc(
      'sm_add_program_package',
      params: {
        'p_regulation': regulationId,
        'p_program': program,
        'p_rows': rows,
        'p_dry_run': dryRun,
      },
    );
    return ImportReport.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<SaveResult> saveProgram({
    int? id,
    required int regulationId,
    required String code,
    required String nameAr,
    required String nameEn,
    required int totalCredits,
    required int maxTerms,
    int? minCredits,
  }) => _save('sm_save_program', {
    'p_id': id,
    'p_regulation': regulationId,
    'p_code': code,
    'p_name_ar': nameAr,
    'p_name_en': nameEn,
    'p_total_credits': totalCredits,
    'p_max_terms': maxTerms,
    'p_min_credits': minCredits,
  });

  Future<String> deleteProgram(int id) =>
      _call('sm_delete_program', {'p_id': id});

  Future<SaveResult> duplicateProgram({
    required int id,
    required int regulationId,
    required String code,
    required String nameAr,
    required String nameEn,
  }) => _save('sm_duplicate_program', {
    'p_id': id,
    'p_regulation': regulationId,
    'p_code': code,
    'p_name_ar': nameAr,
    'p_name_en': nameEn,
  });

  Future<SaveResult> saveCourse({
    int? id,
    required String code,
    required String title,
    required int credits,
    required int lectureHours,
    required int exerciseHours,
    required int labHours,
    required String kind,
    required bool countsInGpa,
  }) => _save('sm_save_course', {
    'p_id': id,
    'p_code': code,
    'p_title': title,
    'p_credits': credits,
    'p_lecture': lectureHours,
    'p_exercise': exerciseHours,
    'p_lab': labHours,
    'p_kind': kind,
    'p_counts_in_gpa': countsInGpa,
  });

  /// أقل ساعات منجزة لتسجيل المادة. [minCredits] = null بيشيل الشرط.
  Future<String> setCourseMinCredits(int id, int? minCredits) =>
      _call('sm_set_course_min_credits', {'p_course': id, 'p_min': minCredits});

  Future<String> deleteCourse(int id) =>
      _call('sm_delete_course', {'p_id': id});

  Future<SaveResult> saveGroup({
    int? id,
    required int programId,
    required String code,
    required String name,
    required String phase,
    required int minCredits,
  }) => _save('sm_save_elective_group', {
    'p_id': id,
    'p_program': programId,
    'p_code': code,
    'p_name': name,
    'p_phase': phase,
    'p_min_credits': minCredits,
  });

  Future<String> deleteGroup(int id) =>
      _call('sm_delete_elective_group', {'p_id': id});

  Future<String> setPlanCourse({
    required int programId,
    required int courseId,
    required String phase,
    required String requirement,
    int? groupId,
    int? year,
    int? term,
  }) => _call('sm_set_plan_course', {
    'p_program': programId,
    'p_course': courseId,
    'p_phase': phase,
    'p_requirement': requirement,
    'p_group': groupId,
    'p_year': year,
    'p_term': term,
  });

  Future<String> removePlanCourse(int programId, int courseId) => _call(
    'sm_remove_plan_course',
    {'p_program': programId, 'p_course': courseId},
  );

  Future<String> _call(String fn, Map<String, dynamic> params) async =>
      await _client.rpc(fn, params: params) as String;

  Future<SaveResult> _save(String fn, Map<String, dynamic> params) async {
    final rows = await _client.rpc(fn, params: params) as List;
    final row = Map<String, dynamic>.from(rows.first as Map);
    return SaveResult(
      result: row['result'] as String,
      id: row['saved_id'] as int?,
    );
  }
}
