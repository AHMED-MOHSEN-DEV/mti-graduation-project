import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/courses_repository.dart';
import '../data/offered_section.dart';
import '../data/plan_course.dart';
import '../../../core/l10n/l10n.dart';

final coursesRepositoryProvider = Provider<CoursesRepository>(
  (ref) => CoursesRepository(ref.watch(supabaseClientProvider)),
);

final offeredSectionsProvider = FutureProvider<List<OfferedSection>>((ref) {
  // بيانات الطالب متفضلش لمستخدم تاني بعد تسجيل الخروج
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(coursesRepositoryProvider).fetchOfferedSections();
});

final myStudyPlanProvider = FutureProvider<List<PlanCourse>>((ref) {
  ref.watch(sessionProvider.select((s) => s?.user.id));
  return ref.watch(coursesRepositoryProvider).fetchMyStudyPlan();
});

enum CourseFilter {
  all,
  available,
  inCart,
  locked;

  /// الاسم بلغة التطبيق الحالية.
  String get label => switch (this) {
        all => tr.all,
        available => tr.available,
        inCart => tr.selected,
        locked => tr.locked,
      };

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

/// مكان مجموعة مواد في الخطة: سنة وترم، أو المرحلة بس لو المواد ملهاش ترم.
typedef PlanSlot = ({int? year, int? term, String? phase});

PlanSlot planSlot(int? year, int? term, String? phase) =>
    (year: year, term: term, phase: year == null ? phase : null);

/// ترتيب الخطة: السنين بالترتيب، وبعدها المواد اللي ملهاش ترم حسب المرحلة.
int comparePlanSlots(PlanSlot a, PlanSlot b) {
  int rank(PlanSlot s) {
    final phase = s.phase == null ? -1 : phaseOrder.indexOf(s.phase!);
    return (s.year ?? 50) * 100 +
        (s.term ?? 9) * 10 +
        (phase < 0 ? phaseOrder.length : phase);
  }

  return rank(a).compareTo(rank(b));
}

class SectionGroup {
  const SectionGroup(this.slot, this.phase, this.sections);

  final PlanSlot slot;
  final String phase;
  final List<OfferedSection> sections;

  String get label => planGroupLabel(slot.year, slot.term, slot.phase);
}

/// بيفلتر ويبحث ويجمّع حسب السنة والترم في الخطة.
List<SectionGroup> groupSections(
  List<OfferedSection> sections, {
  String query = '',
  CourseFilter filter = CourseFilter.all,
}) {
  final bySlot = <PlanSlot, List<OfferedSection>>{};
  for (final s in sections) {
    if (filter.accepts(s) && s.matches(query)) {
      bySlot
          .putIfAbsent(planSlot(s.planYear, s.planTerm, s.phase), () => [])
          .add(s);
    }
  }
  final slots = bySlot.keys.toList()..sort(comparePlanSlots);
  return [
    for (final slot in slots)
      SectionGroup(slot, bySlot[slot]!.first.phase, bySlot[slot]!),
  ];
}
