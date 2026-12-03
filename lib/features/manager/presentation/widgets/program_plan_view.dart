import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/prerequisite_tree.dart';
import '../../../admin/data/prerequisite_models.dart';
import '../../../admin/providers/admin_providers.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/study_plan_grid.dart';
import '../../data/catalog_models.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';
import 'elective_groups_dialog.dart';
import 'plan_course_dialog.dart';
import 'plan_entry_tile.dart';
import 'program_dialogs.dart';
import '../../../../core/l10n/l10n.dart';

/// خطة برنامج للتعديل: بياناته وإجراءاته فوق، وتحتها جدول السنين والترمات.
/// بتتعرض جنب قائمة اللوائح على الديسكتوب، وكصفحة على الموبايل.
class ProgramPlanView extends ConsumerWidget {
  const ProgramPlanView({super.key, required this.programId, this.onDeleted});

  final int programId;

  /// بتتنادى بعد حذف البرنامج (الصفحة تقفل نفسها، والديسكتوب يشيل الاختيار).
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programs = ref.watch(programsProvider).value;
    final program = programs?.where((p) => p.id == programId).firstOrNull;
    final regulation = ref
        .watch(regulationsProvider)
        .value
        ?.where((r) => r.id == program?.regulationId)
        .firstOrNull;
    final plan = programPlanProvider(programId);

    if (program == null) {
      return programs == null
          ? const SkeletonList(itemHeight: 64)
          : EmptyView(
              icon: Icons.search_off,
              title: context.l10n.thisProgramDoesntExist,
            );
    }

    final treeView = ref.watch(planEditorTreeViewProvider);

    return AsyncValueView<List<PlanEntry>>(
      value: ref.watch(plan),
      onRetry: () => ref.invalidate(plan),
      loading: const SkeletonList(itemHeight: 64),
      data: (entries) {
        final header = _Header(
          program: program,
          regulation: regulation,
          entries: entries,
          onDeleted: onDeleted,
        );
        if (treeView) {
          return _PlanTree(
            programId: programId,
            entries: entries,
            header: header,
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.refresh(plan.future),
          child: StudyPlanGrid<PlanEntry>(
            items: entries,
            yearOf: (e) => e.planYear,
            termOf: (e) => e.planTerm,
            creditsOf: (e) => e.course.credits,
            header: header,
            itemBuilder: (context, entry) => PlanEntryTile(
              entry: entry,
              onTap: () => showEditPlanCourseDialog(
                context,
                programId: programId,
                entry: entry,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// الخطة كشجرة: مكان كل مادة من الخطة نفسها (بيتحدث فورًا بعد أي تعديل)، والأسهم من المتطلبات.
/// الضغط على مادة بيعلّم سلسلتها، و"تعديل مكانها في الخطة" بيفتح نفس نافذة التعديل.
class _PlanTree extends ConsumerWidget {
  const _PlanTree({
    required this.programId,
    required this.entries,
    required this.header,
  });

  final int programId;
  final List<PlanEntry> entries;
  final Widget header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final map = ref.watch(programPrerequisiteMapProvider(programId)).value;
    final prereqs = {
      for (final c in map ?? const <CoursePrerequisites>[])
        c.courseId: [for (final p in c.prerequisites) p.code],
    };
    final byId = {for (final e in entries) e.course.id: e};

    if (entries.isEmpty) {
      return ListView(
        children: [
          header,
          SizedBox(
            height: 320,
            child: EmptyView(
              icon: Icons.account_tree_outlined,
              title: context.l10n.noCourses,
            ),
          ),
        ],
      );
    }

    return PrerequisiteTree(
      key: ValueKey('plan-tree-$programId'),
      header: header,
      openLabel: context.l10n.treeEditPlacement,
      onOpen: (c) {
        final entry = byId[c.id];
        if (entry != null) {
          showEditPlanCourseDialog(context, programId: programId, entry: entry);
        }
      },
      courses: [
        for (final e in entries)
          TreeCourse(
            id: e.course.id,
            code: e.course.code,
            title: e.course.title,
            credits: e.course.credits,
            year: e.planYear,
            term: e.planTerm,
            elective: e.isElective,
            statusLabel: e.isElective
                ? context.l10n.planTreeElectiveIn(e.groupName ?? '—')
                : e.planYear == null
                ? context.l10n.planTreeNoPlace
                : context.l10n.planTreeCompulsory,
            prerequisites: prereqs[e.course.id] ?? const [],
          ),
      ],
    );
  }
}

/// مفتاح العرض: شجرة أو جدول.
class _ViewToggle extends ConsumerWidget {
  const _ViewToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(planEditorTreeViewProvider);
    return SegmentedButton<bool>(
      key: const Key('plan-view-mode'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: true,
          icon: const Icon(Icons.account_tree_outlined),
          label: Text(context.l10n.viewTree),
        ),
        ButtonSegment(
          value: false,
          icon: const Icon(Icons.grid_view_outlined),
          label: Text(context.l10n.viewGrid),
        ),
      ],
      selected: {tree},
      onSelectionChanged: (s) =>
          ref.read(planEditorTreeViewProvider.notifier).set(s.first),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.program,
    required this.regulation,
    required this.entries,
    required this.onDeleted,
  });

  final ProgramOption program;
  final Regulation? regulation;
  final List<PlanEntry> entries;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final compulsory = entries
        .where((e) => !e.isElective)
        .fold<int>(0, (sum, e) => sum + e.course.credits);
    final elective = entries
        .where((e) => e.isElective)
        .fold<int>(0, (sum, e) => sum + e.course.credits);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.code,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: AppTheme.monoFontFamily,
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(program.displayName, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            [
              if (regulation != null) regulation!.displayName,
              context.l10n.graduation(creditsLabel(program.totalCredits)),
              context.l10n.compulsoryInThePlan(compulsory),
              context.l10n.electivesAvailable(elective),
              context.l10n.courses2(entries.length),
            ].join(' · '),
            style: muted,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _ViewToggle(),
              FilledButton.icon(
                style: AppTheme.primaryAction(context),
                onPressed: () => showAddPlanCourseDialog(
                  context,
                  programId: program.id,
                  inPlan: {for (final e in entries) e.course.id},
                ),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.addACourseToThe),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () =>
                    showElectiveGroupsDialog(context, programId: program.id),
                icon: const Icon(Icons.folder_copy_outlined),
                label: Text(context.l10n.electiveGroups),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () async {
                  final deleted = await showProgramFormDialog(
                    context,
                    program: program,
                  );
                  // لو البرنامج اتشال مش هيبقى في القايمة
                  if (deleted && context.mounted) {
                    final stillThere = (await ref.read(
                      programsProvider.future,
                    )).any((p) => p.id == program.id);
                    if (!stillThere) onDeleted?.call();
                  }
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text(context.l10n.editProgram2),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => showDuplicateProgramDialog(
                  context,
                  program: program,
                  onCreated: (id) =>
                      ref.read(selectedProgramIdProvider.notifier).set(id),
                ),
                icon: const Icon(Icons.copy_all_outlined),
                label: Text(context.l10n.copyProgram),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
