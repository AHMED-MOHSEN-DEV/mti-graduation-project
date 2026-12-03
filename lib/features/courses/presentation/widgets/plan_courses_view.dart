import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/prerequisite_tree.dart';
import '../../../../core/widgets/study_plan_grid.dart';
import '../../data/plan_course.dart';
import '../../providers/courses_providers.dart';
import 'plan_course_tile.dart';
import 'plan_summary.dart';

/// طريقة عرض الخطة: شجرة المتطلبات أو الجدول (سنة ← ترم). الاختيار بيفضل طول الجلسة.
enum PlanViewMode { tree, grid }

final planViewModeProvider =
    NotifierProvider<ValueController<PlanViewMode>, PlanViewMode>(
      () => ValueController(PlanViewMode.tree),
    );

/// الحالات اللي بتظهر في دليل ألوان الشجرة، بنفس ألوان التطبيق.
List<TreeLegendItem> get planTreeLegend => [
  TreeLegendItem(UiStatus.approved, tr.legendPassed),
  TreeLegendItem(UiStatus.inCart, tr.registeredThisTerm),
  TreeLegendItem(UiStatus.available, tr.availableToRegister),
  TreeLegendItem(UiStatus.locked, tr.locked),
  TreeLegendItem(UiStatus.rejected, tr.legendFailed),
  TreeLegendItem(null, tr.remaining),
];

TreeCourse planTreeCourse(PlanCourse c) => TreeCourse(
  id: c.courseId,
  code: c.code,
  title: c.title,
  credits: c.credits,
  year: c.planYear,
  term: c.planTerm,
  prerequisites: [for (final p in c.prerequisites) p.code],
  status: planUiStatus(c),
  statusLabel: planStatusLabel(c),
  elective: c.isElective,
);

/// خطة طالب (له هو أو لمرشده أو للمنسق): الملخص، ومفتاح الشجرة / الجدول، والمواد.
class PlanCoursesView extends ConsumerWidget {
  const PlanCoursesView({
    super.key,
    required this.courses,
    required this.summary,
  });

  final List<PlanCourse> courses;
  final PlanSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(planViewModeProvider);
    // على الموبايل في الشجرة: أيقونات بس، عشان يكفي جنبه البحث
    final iconsOnly = context.isMobile && mode == PlanViewMode.tree;
    final segmented = SegmentedButton<PlanViewMode>(
      key: const Key('plan-view-mode'),
      showSelectedIcon: false,
      style: iconsOnly
          ? const ButtonStyle(
              visualDensity: VisualDensity.compact,
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            )
          : null,
      segments: [
        ButtonSegment(
          value: PlanViewMode.tree,
          icon: const Icon(Icons.account_tree_outlined),
          tooltip: iconsOnly ? context.l10n.viewTree : null,
          label: iconsOnly ? null : Text(context.l10n.viewTree),
        ),
        ButtonSegment(
          value: PlanViewMode.grid,
          icon: const Icon(Icons.view_week_outlined),
          tooltip: iconsOnly ? context.l10n.viewGrid : null,
          label: iconsOnly ? null : Text(context.l10n.viewGrid),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) =>
          ref.read(planViewModeProvider.notifier).set(s.first),
    );
    final toggle = Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: segmented,
      ),
    );

    if (mode == PlanViewMode.grid) {
      return StudyPlanGrid<PlanCourse>(
        items: courses,
        yearOf: (c) => c.planYear,
        termOf: (c) => c.planTerm,
        creditsOf: (c) => c.credits,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [summary, toggle, const SizedBox(height: 8)],
        ),
        itemBuilder: (context, course) => PlanCourseTile(
          course: course,
          onTap: () => showPlanCourseDetails(context, course),
        ),
      );
    }

    final byId = {for (final c in courses) c.code: c};
    return PrerequisiteTree(
      courses: [for (final c in courses) planTreeCourse(c)],
      legend: planTreeLegend,
      openLabel: context.l10n.treeDetails,
      onOpen: (c) {
        final course = byId[c.code];
        if (course != null) showPlanCourseDetails(context, course);
      },
      toolbarLeading: segmented,
      // الملخص في سطر واحد فوق الشجرة، وعلى الموبايل في الجدول بس (الشجرة محتاجة الشاشة كلها)
      header: context.isMobile ? null : summary.compact,
    );
  }
}
