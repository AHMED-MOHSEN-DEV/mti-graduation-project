import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../admin/providers/admin_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/catalog_models.dart';
import '../data/catalog_repository.dart';
import '../data/manager_models.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(supabaseClientProvider)),
);

final regulationsProvider = FutureProvider<List<Regulation>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(catalogRepositoryProvider).fetchRegulations();
});

/// الأقسام (التخصص الرئيسي) اللي بتضم البرامج.
final departmentsProvider = FutureProvider<List<Department>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(catalogRepositoryProvider).fetchDepartments();
});

final programsProvider = FutureProvider<List<ProgramOption>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(catalogRepositoryProvider).fetchPrograms();
});

final catalogCoursesProvider = FutureProvider<List<CourseInfo>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(catalogRepositoryProvider).fetchCourses();
});

final programPlanProvider = FutureProvider.family<List<PlanEntry>, int>((
  ref,
  programId,
) {
  return ref.watch(catalogRepositoryProvider).fetchPlan(programId);
});

final programGroupsProvider = FutureProvider.family<List<ElectiveGroup>, int>((
  ref,
  programId,
) {
  return ref.watch(catalogRepositoryProvider).fetchGroups(programId);
});

/// البرامج اللي المادة في خطتها (المادة مشتركة، فتعديلها بيظهر في كلها).
final courseProgramsProvider = FutureProvider.family<List<String>, int>((
  ref,
  courseId,
) {
  return ref.watch(catalogRepositoryProvider).fetchCoursePrograms(courseId);
});

/// البرنامج المختار في عرض الديسكتوب (القوائم والتفاصيل جنب بعض).
/// خطة البرنامج في شاشة اللوائح: شجرة (الافتراضي) أو جدول.
final planEditorTreeViewProvider =
    NotifierProvider<ValueController<bool>, bool>(() => ValueController(true));

final selectedProgramIdProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);

/// عمليات الكتالوج. كل عملية بترجع كود النتيجة من الداتابيز،
/// وبعدها بنعمل refresh لكل اللي ممكن يكون اتغير.
class CatalogActions {
  CatalogActions(this._ref);

  final Ref _ref;

  CatalogRepository get _repo => _ref.read(catalogRepositoryProvider);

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
    RegulationGrading? grading,
    String? studySystem,
    int? courseCount,
  }) => _run(() async {
    final saved = await _repo.saveRegulation(
      id: id,
      code: code,
      nameAr: nameAr,
      nameEn: nameEn,
      year: year,
      maxDefault: maxDefault,
      maxHigh: maxHigh,
      threshold: threshold,
      maxSummer: maxSummer,
      maxLow: maxLow,
      lowThreshold: lowThreshold,
      maxSummerLow: maxSummerLow,
      warningThreshold: warningThreshold,
      levelThresholds: levelThresholds,
    );
    if (!saved.ok) return saved;
    if (studySystem != null) {
      final profile = await _repo.setRegulationProfile(
        saved.id!,
        studySystem: studySystem,
        courseCount: courseCount,
      );
      if (profile != 'ok') return SaveResult(result: profile, id: saved.id);
    }
    if (grading == null) return saved;
    final result = await _repo.setRegulationGrading(
      saved.id!,
      gradeLetters: grading.gradeLetters,
      retakeMaxGrade: grading.retakeMaxGrade,
      maxImprovements: grading.maxImprovements,
    );
    return result == 'ok' ? saved : SaveResult(result: result, id: saved.id);
  }());

  Future<String> deleteRegulation(int id) => _run(_repo.deleteRegulation(id));

  Future<String> setRegulationPublished(int id, bool published) =>
      _run(_repo.setRegulationPublished(id, published));

  Future<ImportReport> createRegulationPackage({
    required Map<String, dynamic> regulation,
    required Map<String, dynamic> program,
    required List<Map<String, String>> rows,
    required bool dryRun,
  }) async {
    final report = await _repo.createRegulationPackage(
      regulation: regulation,
      program: program,
      rows: rows,
      dryRun: dryRun,
    );
    if (report.applied) await refresh();
    return report;
  }

  Future<ImportReport> addProgramPackage({
    required int regulationId,
    required Map<String, dynamic> program,
    required List<Map<String, String>> rows,
    required bool dryRun,
  }) async {
    final report = await _repo.addProgramPackage(
      regulationId: regulationId,
      program: program,
      rows: rows,
      dryRun: dryRun,
    );
    if (report.applied) await refresh();
    return report;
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
  }) => _run(
    _repo.saveProgram(
      id: id,
      regulationId: regulationId,
      code: code,
      nameAr: nameAr,
      nameEn: nameEn,
      totalCredits: totalCredits,
      maxTerms: maxTerms,
      minCredits: minCredits,
    ),
  );

  Future<String> deleteProgram(int id) => _run(_repo.deleteProgram(id));

  Future<SaveResult> duplicateProgram({
    required int id,
    required int regulationId,
    required String code,
    required String nameAr,
    required String nameEn,
  }) => _run(
    _repo.duplicateProgram(
      id: id,
      regulationId: regulationId,
      code: code,
      nameAr: nameAr,
      nameEn: nameEn,
    ),
  );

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
    int? minEarnedCredits,
    bool setMinEarnedCredits = false,
  }) => _run(() async {
    final saved = await _repo.saveCourse(
      id: id,
      code: code,
      title: title,
      credits: credits,
      lectureHours: lectureHours,
      exerciseHours: exerciseHours,
      labHours: labHours,
      kind: kind,
      countsInGpa: countsInGpa,
    );
    if (!saved.ok || !setMinEarnedCredits) return saved;
    final result = await _repo.setCourseMinCredits(saved.id!, minEarnedCredits);
    return result == 'ok' ? saved : SaveResult(result: result, id: saved.id);
  }());

  Future<String> deleteCourse(int id) => _run(_repo.deleteCourse(id));

  Future<SaveResult> saveGroup({
    int? id,
    required int programId,
    required String code,
    required String name,
    required String phase,
    required int minCredits,
  }) => _run(
    _repo.saveGroup(
      id: id,
      programId: programId,
      code: code,
      name: name,
      phase: phase,
      minCredits: minCredits,
    ),
  );

  Future<String> deleteGroup(int id) => _run(_repo.deleteGroup(id));

  Future<String> setPlanCourse({
    required int programId,
    required int courseId,
    required String phase,
    required String requirement,
    int? groupId,
    int? year,
    int? term,
  }) => _run(
    _repo.setPlanCourse(
      programId: programId,
      courseId: courseId,
      phase: phase,
      requirement: requirement,
      groupId: groupId,
      year: year,
      term: term,
    ),
  );

  Future<String> removePlanCourse(int programId, int courseId) =>
      _run(_repo.removePlanCourse(programId, courseId));

  Future<T> _run<T>(Future<T> action) async {
    try {
      return await action;
    } finally {
      await refresh();
    }
  }

  Future<SaveResult> saveDepartment({
    int? id,
    required String code,
    required String nameAr,
    required String nameEn,
  }) => _run(
    _repo.saveDepartment(id: id, code: code, nameAr: nameAr, nameEn: nameEn),
  );

  Future<String> deleteDepartment(int id) => _run(_repo.deleteDepartment(id));

  Future<String> setProgramDepartment(int programId, int? departmentId) =>
      _run(_repo.setProgramDepartment(programId, departmentId));

  Future<void> refresh() async {
    _ref.invalidate(regulationsProvider);
    _ref.invalidate(programsProvider);
    _ref.invalidate(departmentsProvider);
    // الشعب والجدول بيقسموا البرامج بالقسم من نطاق الحساب
    _ref.invalidate(accountScopeProvider);
    _ref.invalidate(catalogCoursesProvider);
    _ref.invalidate(programPlanProvider);
    _ref.invalidate(programGroupsProvider);
    // شاشة المتطلبات بتعرض نفس المواد
    _ref.invalidate(prerequisiteMapProvider);
    _ref.invalidate(offeredSectionsProvider);
    _ref.invalidate(myStudyPlanProvider);
    try {
      await Future.wait<Object>([
        _ref.read(regulationsProvider.future),
        _ref.read(programsProvider.future),
      ]).timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشات نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final catalogActionsProvider = Provider<CatalogActions>(
  (ref) => CatalogActions(ref),
);
