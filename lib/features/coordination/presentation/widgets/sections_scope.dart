import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/utils/formatters.dart';
import '../../../admin/data/prerequisite_models.dart';
import '../../../admin/providers/admin_providers.dart';
import '../../../auth/data/account_scope.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../courses/providers/courses_providers.dart';
import '../../data/coordination_models.dart';

/// القسم المختار في شاشة الشعب: null = كل الأقسام، [noDepartmentId] = البرامج اللي من غير قسم.
final sectionsDepartmentProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

/// البرنامج والسنة والترم المختارين (للقائمة والجدول الأسبوعي مع بعض).
final timetableProgramProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);
final timetableYearProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);
final timetableTermProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);

/// رقم "القسم" للبرامج اللي ملهاش قسم.
const noDepartmentId = 0;

/// قسم (التخصص الرئيسي) وبرامجه (التخصصات الفرعية).
class DepartmentGroup {
  const DepartmentGroup({
    required this.id,
    required this.name,
    required this.programs,
    this.code,
  });

  final int id;
  final String? code;
  final String name;
  final List<ScopeProgram> programs;
}

/// البرامج مجمعة بالقسم، والأقسام بالاسم (اللي من غير قسم في الآخر).
List<DepartmentGroup> departmentGroups(List<ScopeProgram> programs) {
  final byId = <int, List<ScopeProgram>>{};
  for (final p in programs) {
    byId.putIfAbsent(p.departmentId ?? noDepartmentId, () => []).add(p);
  }
  final groups = [
    for (final e in byId.entries)
      DepartmentGroup(
        id: e.key,
        code: e.value.first.departmentCode,
        name: e.key == noDepartmentId
            ? tr.noDepartment
            : (e.value.first.departmentName ?? e.value.first.departmentCode ?? ''),
        programs: [...e.value]..sort((a, b) => a.code.compareTo(b.code)),
      ),
  ];
  groups.sort((a, b) {
    if (a.id == noDepartmentId) return 1;
    if (b.id == noDepartmentId) return -1;
    return a.name.compareTo(b.name);
  });
  return groups;
}

/// الاختيار الحالي: القسم ← البرنامج ← السنة والترم.
class SectionsSelection {
  const SectionsSelection({
    required this.departments,
    required this.allPrograms,
    this.department,
    this.program,
    this.year,
    this.term,
  });

  final List<DepartmentGroup> departments;
  final List<ScopeProgram> allPrograms;

  /// null = كل الأقسام.
  final DepartmentGroup? department;

  /// null = كل برامج القسم.
  final ScopeProgram? program;
  final int? year;
  final int? term;

  /// البرامج اللي بتتعرض حسب القسم.
  List<ScopeProgram> get programs => department?.programs ?? allPrograms;

  bool get filtered => department != null || program != null;
}

final sectionsSelectionProvider = Provider<SectionsSelection>((ref) {
  final all = ref.watch(accountScopeProvider).value?.programs ?? const [];
  final departments = departmentGroups(all);
  final chosenDepartment = ref.watch(sectionsDepartmentProvider);
  // قسم واحد بس = هو الاختيار
  final department = departments.length == 1
      ? departments.single
      : departments.where((d) => d.id == chosenDepartment).firstOrNull;
  final programs = department?.programs ?? all;
  final chosenProgram = ref.watch(timetableProgramProvider);
  final program =
      programs.where((p) => p.id == chosenProgram).firstOrNull ??
      (programs.length == 1 ? programs.single : null);
  return SectionsSelection(
    departments: departments,
    allPrograms: all,
    department: department,
    program: program,
    year: program == null ? null : ref.watch(timetableYearProvider),
    term: program == null ? null : ref.watch(timetableTermProvider),
  );
});

/// مكان كل مادة في خطط البرامج المختارة (`admin_prerequisite_map` لكل برنامج):
/// كود المادة ← أماكنها. null = مفيش فلتر (كل الأقسام).
final sectionsPlacementProvider =
    Provider<AsyncValue<Map<int, List<CoursePrerequisites>>?>>((ref) {
      final selection = ref.watch(sectionsSelectionProvider);
      if (!selection.filtered) return const AsyncData(null);
      final ids = selection.program != null
          ? [selection.program!.id]
          : [for (final p in selection.programs) p.id];
      final placement = <int, List<CoursePrerequisites>>{};
      for (final id in ids) {
        final plan = ref.watch(programPrerequisiteMapProvider(id));
        if (plan.hasError && !plan.hasValue) {
          return AsyncError(plan.error!, plan.stackTrace ?? StackTrace.empty);
        }
        if (!plan.hasValue) return const AsyncLoading();
        for (final c in plan.value!) {
          placement.putIfAbsent(c.courseId, () => []).add(c);
        }
      }
      return AsyncData(placement);
    });

/// الشعبة جوه الاختيار؟ (مادتها في خطة برنامج مختار، وفي السنة والترم لو اتحددوا)
bool sectionInScope(
  StaffSection s,
  Map<int, List<CoursePrerequisites>>? placement, {
  int? year,
  int? term,
}) {
  if (placement == null) return true;
  final places = placement[s.courseId];
  if (places == null) return false;
  return places.any(
    (c) =>
        (year == null || c.planYear == year) &&
        (term == null || c.planTerm == term),
  );
}

/// السنة والترم للمادة في البرنامج المختار (للعناوين في القائمة).
({int? year, int? term}) placementOf(
  StaffSection s,
  Map<int, List<CoursePrerequisites>> placement,
) {
  final c = placement[s.courseId]?.first;
  return (year: c?.planYear, term: c?.planTerm);
}

/// اختيار القسم ثم البرنامج ثم السنة والترم.
/// ديسكتوب وتابلت: الاختيارات ظاهرة. موبايل: سطر واحد بالاختيار الحالي و"تغيير" بيفتحها من تحت،
/// عشان القائمة والجدول ياخدوا الشاشة.
class SectionsScopeBar extends ConsumerWidget {
  const SectionsScopeBar({super.key, this.onManageDepartments});

  /// "إدارة الأقسام" (للأدمن ومسئول النظام).
  final VoidCallback? onManageDepartments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(sectionsSelectionProvider);
    if (selection.allPrograms.isEmpty) return const SizedBox.shrink();
    if (!context.isMobile) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: _ScopeChoices(onManageDepartments: onManageDepartments),
      );
    }

    final theme = Theme.of(context);
    final parts = [
      selection.department?.name ?? context.l10n.allDepartments,
      if (selection.program != null) selection.program!.code,
      if (selection.year != null) planYearLabel(selection.year),
      if (selection.term != null) planTermLabel(selection.term),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        shape: Brand.shape(side: BorderSide(color: context.brand.hairline)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('sections-scope'),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (sheetContext) => SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.chooseSectionsScope,
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    _ScopeChoices(onManageDepartments: onManageDepartments),
                    const SizedBox(height: 12),
                    FilledButton(
                      key: const Key('sections-scope-done'),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text(context.l10n.close),
                    ),
                  ],
                ),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.account_tree_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    parts.join(' › '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  context.l10n.change,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopeChoices extends ConsumerWidget {
  const _ScopeChoices({this.onManageDepartments});

  final VoidCallback? onManageDepartments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selection = ref.watch(sectionsSelectionProvider);
    final placement = ref.watch(sectionsPlacementProvider).value;
    final years = selection.program == null || placement == null
        ? const <int>[]
        : ({
            for (final places in placement.values)
              for (final c in places) ?c.planYear,
          }.toList()..sort());

    void setDepartment(int? id) {
      ref.read(sectionsDepartmentProvider.notifier).set(id);
      ref.read(timetableProgramProvider.notifier).set(null);
      ref.read(timetableYearProvider.notifier).set(null);
      ref.read(timetableTermProvider.notifier).set(null);
    }

    void setProgram(int? id) {
      ref.read(timetableProgramProvider.notifier).set(id);
      ref.read(timetableYearProvider.notifier).set(null);
      ref.read(timetableTermProvider.notifier).set(null);
    }

    Widget label(String text) => SizedBox(
      width: 72,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    Widget row(String title, List<Widget> chips, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label(title),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [...chips, ?trailing],
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // التخصص الرئيسي
        row(
          l10n.department,
          [
            if (selection.departments.length > 1)
              ChoiceChip(
                key: const Key('department-all'),
                label: Text(l10n.allDepartments),
                selected: selection.department == null,
                onSelected: (_) => setDepartment(null),
              ),
            for (final d in selection.departments)
              ChoiceChip(
                key: Key('department-chip-${d.id}'),
                label: Text(d.name),
                selected: selection.department?.id == d.id,
                onSelected: (_) => setDepartment(d.id),
              ),
          ],
          trailing: onManageDepartments == null
              ? null
              : TextButton.icon(
                  key: const Key('sections-manage-departments'),
                  onPressed: onManageDepartments,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(l10n.manageDepartments),
                ),
        ),
        // التخصص الفرعي
        row(l10n.program, [
          if (selection.programs.length > 1)
            ChoiceChip(
              key: const Key('program-all'),
              label: Text(l10n.allPrograms),
              selected: selection.program == null,
              onSelected: (_) => setProgram(null),
            ),
          for (final p in selection.programs)
            Tooltip(
              message: '${p.name} · ${p.regulationName}',
              child: ChoiceChip(
                key: Key('program-chip-${p.id}'),
                label: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: p.name),
                      TextSpan(
                        text: '  ${p.code}',
                        style: Brand.code(context, size: 11),
                      ),
                    ],
                  ),
                ),
                selected: selection.program?.id == p.id,
                onSelected: (_) => setProgram(p.id),
              ),
            ),
        ]),
        if (selection.program != null && years.isNotEmpty) ...[
          row(l10n.year, [
            ChoiceChip(
              key: const Key('year-all'),
              label: Text(l10n.allYears),
              selected: selection.year == null,
              onSelected: (_) =>
                  ref.read(timetableYearProvider.notifier).set(null),
            ),
            for (final y in years)
              ChoiceChip(
                key: Key('year-chip-$y'),
                label: Text(planYearLabel(y)),
                selected: selection.year == y,
                onSelected: (_) =>
                    ref.read(timetableYearProvider.notifier).set(y),
              ),
          ]),
          row(l10n.term, [
            for (final t in const <int?>[null, 1, 2])
              ChoiceChip(
                key: Key('term-chip-${t ?? 'all'}'),
                label: Text(t == null ? l10n.allTerms : planTermLabel(t)),
                selected: selection.term == t,
                onSelected: (_) =>
                    ref.read(timetableTermProvider.notifier).set(t),
              ),
          ]),
        ],
      ],
    );
  }
}
