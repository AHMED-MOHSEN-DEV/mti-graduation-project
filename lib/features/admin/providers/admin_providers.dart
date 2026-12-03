import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/admin_repository.dart';
import '../data/grade_models.dart';
import '../data/prerequisite_models.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(supabaseClientProvider)),
);

final prerequisiteMapProvider = FutureProvider<List<CoursePrerequisites>>((
  ref,
) {
  ref.watch(dataScopeProvider);
  return ref.watch(adminRepositoryProvider).fetchPrerequisiteMap();
});

/// خريطة متطلبات برنامج واحد (لشجرة المواد).
final programPrerequisiteMapProvider =
    FutureProvider.family<List<CoursePrerequisites>, int>((ref, programId) {
      ref.watch(dataScopeProvider);
      ref.watch(prerequisiteMapProvider);
      return ref
          .watch(adminRepositoryProvider)
          .fetchPrerequisiteMap(programId: programId);
    });

/// البرنامج المعروض في شجرة المواد. null = أول برنامج.
final treeProgramIdProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);

/// عرض شاشة المواد: قائمة (لإدارة المتطلبات) أو شجرة.
final adminCoursesTreeViewProvider =
    NotifierProvider<ValueController<bool>, bool>(() => ValueController(false));

/// البرنامج المعروض في قائمة المواد. null = كل المواد (ومتطلبات كل مادة من أول برنامج هي فيه).
final listProgramIdProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);

/// مواد القائمة: برنامج واحد أو كل المواد.
final adminCoursesMapProvider = FutureProvider<List<CoursePrerequisites>>((
  ref,
) {
  final programId = ref.watch(listProgramIdProvider);
  return programId == null
      ? ref.watch(prerequisiteMapProvider.future)
      : ref.watch(programPrerequisiteMapProvider(programId).future);
});

/// المواد اللي تنفع متطلب لمادة في برنامج معين (الدائرة بتتحسب جوه البرنامج).
final prerequisiteCandidatesProvider = FutureProvider.autoDispose
    .family<List<PrerequisiteCandidate>, (int, int?)>(
      (ref, key) => ref
          .watch(adminRepositoryProvider)
          .fetchCandidates(key.$1, programId: key.$2),
    );

final passingGradesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchPassingGrades(),
);

final adminCourseSearchProvider =
    NotifierProvider<ValueController<String>, String>(
      () => ValueController(''),
    );

/// المادة المختارة في عرض الديسكتوب (القائمة والتفاصيل جنب بعض).
final selectedAdminCourseIdProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

class CourseGroup {
  const CourseGroup(this.slot, this.phase, this.courses);

  final PlanSlot slot;

  /// null = مواد مش في خطة أي برنامج.
  final String? phase;
  final List<CoursePrerequisites> courses;

  String get label => planGroupLabel(slot.year, slot.term, slot.phase);
}

/// بيبحث ويجمّع حسب السنة والترم في الخطة الدراسية.
List<CourseGroup> groupCourses(
  List<CoursePrerequisites> courses, {
  String query = '',
}) {
  final bySlot = <PlanSlot, List<CoursePrerequisites>>{};
  for (final c in courses) {
    if (c.matches(query)) {
      bySlot
          .putIfAbsent(planSlot(c.planYear, c.planTerm, c.phase), () => [])
          .add(c);
    }
  }
  final slots = bySlot.keys.toList()..sort(comparePlanSlots);
  return [
    for (final slot in slots)
      CourseGroup(slot, bySlot[slot]!.first.phase, bySlot[slot]!),
  ];
}

// ---------- الطلاب والدرجات ----------

final adminStudentsProvider = FutureProvider<List<AdminStudent>>((ref) {
  ref.watch(dataScopeProvider);
  return ref.watch(adminRepositoryProvider).fetchStudents();
});

final adminStudentPlanProvider = FutureProvider.autoDispose
    .family<List<PlanCourse>, String>(
      (ref, studentId) =>
          ref.watch(adminRepositoryProvider).fetchStudentPlan(studentId),
    );

final semestersProvider = FutureProvider<List<SemesterOption>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchSemesters(),
);

final allGradesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchAllGrades(),
);

/// عمليات الدرجات. كل عملية بترجع كود النتيجة من الداتابيز،
/// وبعدها بتعمل refresh لخطة الطالب وملخصه.
class GradeActions {
  GradeActions(this._ref);

  final Ref _ref;

  AdminRepository get _repo => _ref.read(adminRepositoryProvider);

  Future<String> setGrade(
    String studentId,
    int courseId,
    int semesterId,
    String grade,
  ) => _run(studentId, _repo.setGrade(studentId, courseId, semesterId, grade));

  Future<String> deleteGrade(String studentId, int courseId, int semesterId) =>
      _run(studentId, _repo.deleteGrade(studentId, courseId, semesterId));

  Future<SemesterGradesResult> setSemesterGrades(
    String studentId,
    int semesterId,
    Map<int, String> grades,
  ) async {
    try {
      return await _repo.setSemesterGrades(studentId, semesterId, grades);
    } finally {
      await refresh(studentId);
    }
  }

  Future<String> _run(String studentId, Future<String> action) async {
    try {
      return await action;
    } finally {
      await refresh(studentId);
    }
  }

  Future<void> refresh(String studentId) async {
    _ref.invalidate(adminStudentsProvider);
    _ref.invalidate(adminStudentPlanProvider(studentId));
    try {
      await Future.wait<Object>([
        _ref.read(adminStudentsProvider.future),
        _ref.read(adminStudentPlanProvider(studentId).future),
      ]).timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشة نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final gradeActionsProvider = Provider<GradeActions>((ref) => GradeActions(ref));

/// عمليات المتطلبات. كل عملية بترجع كود النتيجة من الداتابيز،
/// وبعدها بتعمل refresh للخريطة.
class PrerequisiteActions {
  PrerequisiteActions(this._ref);

  final Ref _ref;

  AdminRepository get _repo => _ref.read(adminRepositoryProvider);

  Future<String> add(
    int courseId,
    int prerequisiteId,
    String minGrade, {
    int? programId,
  }) => _run(
    _repo.addPrerequisite(
      courseId,
      prerequisiteId,
      minGrade,
      programId: programId,
    ),
  );

  Future<String> updateGrade(
    int courseId,
    int prerequisiteId,
    String minGrade, {
    int? programId,
  }) => _run(
    _repo.updatePrerequisiteGrade(
      courseId,
      prerequisiteId,
      minGrade,
      programId: programId,
    ),
  );

  Future<String> remove(int courseId, int prerequisiteId, {int? programId}) =>
      _run(
        _repo.removePrerequisite(
          courseId,
          prerequisiteId,
          programId: programId,
        ),
      );

  Future<String> _run(Future<String> action) async {
    try {
      return await action;
    } finally {
      await refresh();
    }
  }

  Future<void> refresh() async {
    _ref.invalidate(prerequisiteMapProvider);
    _ref.invalidate(prerequisiteCandidatesProvider);
    try {
      await _ref
          .read(adminCoursesMapProvider.future)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشة نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final prerequisiteActionsProvider = Provider<PrerequisiteActions>(
  (ref) => PrerequisiteActions(ref),
);
