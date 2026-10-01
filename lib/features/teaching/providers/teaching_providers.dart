import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../../courses/providers/courses_providers.dart';
import '../data/teaching_models.dart';
import '../data/teaching_repository.dart';

final teachingRepositoryProvider = Provider<TeachingRepository>(
  (ref) => TeachingRepository(ref.watch(supabaseClientProvider)),
);

final teachingSectionsProvider = FutureProvider<List<TeachingSection>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(teachingRepositoryProvider).fetchSections();
});

final rosterProvider = FutureProvider.autoDispose.family<List<RosterStudent>, int>(
  (ref, sectionId) => ref.watch(teachingRepositoryProvider).fetchRoster(sectionId),
);

final gradeLettersProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(teachingRepositoryProvider).fetchGradeLetters(),
);

final teachingSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

final rosterSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

/// الشعبة المختارة في عرض الديسكتوب.
final selectedTeachingSectionProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

/// رصد الدرجات. كل عملية بترجع كود النتيجة، وبعدها بنحدّث الكشف.
class TeachingActions {
  TeachingActions(this._ref);

  final Ref _ref;

  Future<String> setGrade(int sectionId, String studentId, String? grade) async {
    try {
      return await _ref
          .read(teachingRepositoryProvider)
          .setGrade(sectionId, studentId, grade);
    } finally {
      _ref.invalidate(rosterProvider(sectionId));
      try {
        await _ref
            .read(rosterProvider(sectionId).future)
            .timeout(const Duration(seconds: 8));
      } catch (_) {
        // الشاشة نفسها بتعرض حالة الخطأ وزرار إعادة المحاولة
      }
    }
  }
}

final teachingActionsProvider =
    Provider<TeachingActions>((ref) => TeachingActions(ref));
