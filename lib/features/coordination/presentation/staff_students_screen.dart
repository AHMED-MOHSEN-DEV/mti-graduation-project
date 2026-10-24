import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/study_plan_grid.dart';
import '../../admin/data/grade_models.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/presentation/widgets/plan_course_tile.dart';
import '../../courses/presentation/widgets/plan_summary.dart';
import '../providers/coordination_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../transcript/presentation/transcript_screen.dart';

/// كل الطلاب بمعدلهم وساعاتهم. الضغط على طالب بيفتح خطته الدراسية.
/// [basePath] هو مسار الدور (`/coordinator`).
class StaffStudentsScreen extends ConsumerWidget {
  const StaffStudentsScreen({super.key, required this.basePath});

  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<AdminStudent>>(
      value: ref.watch(staffStudentsProvider),
      onRetry: () => ref.invalidate(staffStudentsProvider),
      loading: const SkeletonList(itemHeight: 72),
      data: (students) {
        if (students.isEmpty) {
          return EmptyView(
            icon: Icons.groups_outlined,
            title: context.l10n.noStudents,
            message: context.l10n.noStudentAccountsHaveBeen2,
          );
        }
        final query = ref.watch(staffStudentSearchProvider);
        final shown = [
          for (final s in students)
            if (s.matches(query)) s,
        ];
        final muted = Theme.of(context).colorScheme.onSurfaceVariant;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: ref.read(staffStudentSearchProvider.notifier).set,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: context.l10n.searchByUniversityCodeOr,
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(staffStudentsProvider.future),
                child: shown.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 80),
                          EmptyView(icon: Icons.search_off, title: context.l10n.noResults),
                        ],
                      )
                    : ListView.separated(
                        key: const Key('staff-students-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final s = shown[i];
                          return ListTile(
                            onTap: () => context.push('$basePath/student/${s.id}'),
                            leading: const Icon(Icons.person_outline),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.universityCode,
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontFamily: AppTheme.monoFontFamily,
                                    fontSize: 12,
                                    color: muted,
                                  ),
                                ),
                                Text(s.fullName),
                              ],
                            ),
                            subtitle: Text([
                              s.program,
                              levelLabel(s.level),
                              context.l10n.ofCredits(s.earnedCredits, s.totalCredits),
                            ].join(' · ')),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(context.l10n.gpa,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: muted)),
                                Text(s.gpa?.toStringAsFixed(2) ?? '—',
                                    style: Theme.of(context).textTheme.titleMedium),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// خطة طالب: الملخص فوق، والجدول بحالة كل مادة. للقراءة بس.
class StaffStudentPlanScreen extends ConsumerWidget {
  const StaffStudentPlanScreen({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = staffStudentPlanProvider(studentId);
    final student = ref
        .watch(staffStudentsProvider)
        .value
        ?.where((s) => s.id == studentId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(student?.fullName ?? context.l10n.studentPlan)),
      body: SafeArea(
        child: AsyncValueView<List<PlanCourse>>(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          loading: const SkeletonList(itemHeight: 72),
          data: (courses) {
            if (courses.isEmpty) {
              return EmptyView(
                icon: Icons.account_tree_outlined,
                title: context.l10n.thisStudentHasNoStudy,
              );
            }
            return StudyPlanGrid<PlanCourse>(
              items: courses,
              yearOf: (c) => c.planYear,
              termOf: (c) => c.planTerm,
              creditsOf: (c) => c.credits,
              header: PlanSummary(
                courses: courses,
                earnedCredits: student?.earnedCredits ?? 0,
                totalCredits: student?.totalCredits,
                gpa: student?.gpa,
                onTranscript: () => openTranscript(context, studentId: studentId),
              ),
              itemBuilder: (context, course) => PlanCourseTile(
                course: course,
                onTap: () => showPlanCourseDetails(context, course),
              ),
            );
          },
        ),
      ),
    );
  }
}
