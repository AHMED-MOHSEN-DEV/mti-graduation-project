import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/study_plan_grid.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/presentation/widgets/plan_course_tile.dart';
import '../../courses/presentation/widgets/plan_summary.dart';
import '../../registration/data/registration.dart';
import '../data/advising_models.dart';
import '../providers/advising_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../transcript/presentation/transcript_screen.dart';

/// طلاب المرشد: ملخص كل طالب، والضغط عليه بيفتح خطته الدراسية.
class StudentsScreen extends ConsumerWidget {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<AdvisedStudent>>(
      value: ref.watch(advisedStudentsProvider),
      onRetry: () => ref.invalidate(advisedStudentsProvider),
      loading: const SkeletonList(itemHeight: 72),
      data: (students) {
        if (students.isEmpty) {
          return EmptyView(
            icon: Icons.groups_outlined,
            title: context.l10n.noStudents,
            message: context.l10n.noStudentsHaveBeenAssigned,
          );
        }
        final query = ref.watch(studentSearchProvider);
        final shown = [
          for (final s in students)
            if (s.matches(query)) s,
        ];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: ref.read(studentSearchProvider.notifier).set,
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
                onRefresh: () => ref.read(advisingActionsProvider).refresh(),
                child: shown.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 80),
                          EmptyView(icon: Icons.search_off, title: context.l10n.noResults),
                        ],
                      )
                    : ListView.separated(
                        key: const Key('students-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) => _StudentTile(shown[i]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile(this.student);

  final AdvisedStudent student;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final request = student.requestStatus;

    return ListTile(
      onTap: () => context.push('/advisor/student/${student.studentId}'),
      leading: const Icon(Icons.person_outline),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            student.universityCode,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: AppTheme.monoFontFamily,
              fontSize: 12,
              color: muted,
            ),
          ),
          Text(student.fullName),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 10,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              [
                levelLabel(student.level),
                context.l10n.gpa2(student.gpa?.toStringAsFixed(2) ?? '—'),
                context.l10n.ofCredits3(student.earnedCredits, student.programCredits),
              ].join(' · '),
            ),
            // مسودة الطالب لسه ماتبعتتش للمرشد، فمنعرضهاش
            if (request != null && request != RequestStatus.draft)
              StatusBadge(request.uiStatus, label: advisorStatusLabel(request)),
            if (student.warningsCount > 0)
              StatusBadge(UiStatus.warning,
                  label: context.l10n.academicWarning(student.warningsCount)),
            if (student.status != 'active')
              StatusBadge(UiStatus.locked, label: context.l10n.notActive, showIcon: false),
          ],
        ),
      ),
      trailing: const Icon(Icons.chevron_left),
    );
  }
}

/// خطة طالب من طلاب المرشد: الملخص فوق، والجدول بحالة كل مادة.
class StudentDetailScreen extends ConsumerWidget {
  const StudentDetailScreen({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = advisedStudentPlanProvider(studentId);
    final student = ref
        .watch(advisedStudentsProvider)
        .value
        ?.where((s) => s.studentId == studentId)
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
                totalCredits: student?.programCredits,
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
