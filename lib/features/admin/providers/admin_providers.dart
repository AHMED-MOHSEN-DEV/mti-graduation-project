import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/admin_repository.dart';
import '../data/prerequisite_models.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(supabaseClientProvider)),
);

final prerequisiteMapProvider =
    FutureProvider<List<CoursePrerequisites>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(adminRepositoryProvider).fetchPrerequisiteMap();
});

final prerequisiteCandidatesProvider = FutureProvider.autoDispose
    .family<List<PrerequisiteCandidate>, int>(
  (ref, courseId) =>
      ref.watch(adminRepositoryProvider).fetchCandidates(courseId),
);

final passingGradesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(adminRepositoryProvider).fetchPassingGrades(),
);

final adminCourseSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

/// المادة المختارة في عرض الديسكتوب (القائمة والتفاصيل جنب بعض).
final selectedAdminCourseIdProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

class CourseGroup {
  const CourseGroup(this.phase, this.courses);

  /// null = مواد مش في خطة أي برنامج.
  final String? phase;
  final List<CoursePrerequisites> courses;
}

/// بيبحث ويجمّع حسب المرحلة، بترتيب الخطة الدراسية.
List<CourseGroup> groupCourses(
  List<CoursePrerequisites> courses, {
  String query = '',
}) {
  final byPhase = <String?, List<CoursePrerequisites>>{};
  for (final c in courses) {
    if (c.matches(query)) byPhase.putIfAbsent(c.phase, () => []).add(c);
  }
  int index(String? phase) {
    final i = phase == null ? -1 : phaseOrder.indexOf(phase);
    return i < 0 ? phaseOrder.length : i;
  }

  final phases = byPhase.keys.toList()
    ..sort((a, b) => index(a).compareTo(index(b)));
  return [for (final p in phases) CourseGroup(p, byPhase[p]!)];
}

/// عمليات المتطلبات. كل عملية بترجع كود النتيجة من الداتابيز،
/// وبعدها بتعمل refresh للخريطة.
class PrerequisiteActions {
  PrerequisiteActions(this._ref);

  final Ref _ref;

  AdminRepository get _repo => _ref.read(adminRepositoryProvider);

  Future<String> add(int courseId, int prerequisiteId, String minGrade) =>
      _run(_repo.addPrerequisite(courseId, prerequisiteId, minGrade));

  Future<String> updateGrade(
          int courseId, int prerequisiteId, String minGrade) =>
      _run(_repo.updatePrerequisiteGrade(courseId, prerequisiteId, minGrade));

  Future<String> remove(int courseId, int prerequisiteId) =>
      _run(_repo.removePrerequisite(courseId, prerequisiteId));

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
          .read(prerequisiteMapProvider.future)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // الشاشة نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
    }
  }
}

final prerequisiteActionsProvider = Provider<PrerequisiteActions>(
  (ref) => PrerequisiteActions(ref),
);
