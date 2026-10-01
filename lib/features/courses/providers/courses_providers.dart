import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/courses_repository.dart';
import '../data/offered_section.dart';

final coursesRepositoryProvider = Provider<CoursesRepository>(
  (ref) => CoursesRepository(ref.watch(supabaseClientProvider)),
);

final offeredSectionsProvider = FutureProvider<List<OfferedSection>>((ref) {
  // بيانات الطالب متفضلش لمستخدم تاني بعد تسجيل الخروج
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(coursesRepositoryProvider).fetchOfferedSections();
});

enum CourseFilter {
  all('الكل'),
  available('متاحة'),
  inCart('في السلة'),
  locked('مقفولة');

  const CourseFilter(this.label);

  final String label;

  bool accepts(OfferedSection s) => switch (this) {
        all => true,
        available => s.canAdd,
        inCart => s.isMine,
        locked => !s.canAdd && !s.isMine,
      };
}

class ValueController<T> extends Notifier<T> {
  ValueController(this._initial);

  final T _initial;

  @override
  T build() => _initial;

  void set(T value) => state = value;
}

final courseSearchProvider =
    NotifierProvider<ValueController<String>, String>(() => ValueController(''));

final courseFilterProvider = NotifierProvider<ValueController<CourseFilter>, CourseFilter>(
    () => ValueController(CourseFilter.all));

/// السكشن المختار في عرض الديسكتوب (القائمة والتفاصيل جنب بعض).
final selectedSectionIdProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

/// ترتيب المراحل في العرض.
const phaseOrder = ['preparatory', 'basic', 'specialized'];

class SectionGroup {
  const SectionGroup(this.phase, this.sections);

  final String phase;
  final List<OfferedSection> sections;
}

/// بيفلتر ويبحث ويجمّع حسب المرحلة.
List<SectionGroup> groupSections(
  List<OfferedSection> sections, {
  String query = '',
  CourseFilter filter = CourseFilter.all,
}) {
  final byPhase = <String, List<OfferedSection>>{};
  for (final s in sections) {
    if (filter.accepts(s) && s.matches(query)) {
      byPhase.putIfAbsent(s.phase, () => []).add(s);
    }
  }
  final phases = byPhase.keys.toList()
    ..sort((a, b) => _phaseIndex(a).compareTo(_phaseIndex(b)));
  return [for (final p in phases) SectionGroup(p, byPhase[p]!)];
}

int _phaseIndex(String phase) {
  final i = phaseOrder.indexOf(phase);
  return i < 0 ? phaseOrder.length : i;
}
