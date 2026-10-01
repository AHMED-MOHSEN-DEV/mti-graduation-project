import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/study_plan_grid.dart';
import '../../registration/providers/registration_providers.dart';
import '../data/plan_course.dart';
import '../providers/courses_providers.dart';
import 'widgets/plan_course_tile.dart';
import 'widgets/plan_summary.dart';

/// خطة الطالب: كل مواد البرنامج في جدول (سنة ← ترم)، ومع كل مادة حالته فيها،
/// عشان يعرف خلص إيه وفاضله إيه.
class StudyPlanScreen extends ConsumerWidget {
  const StudyPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(academicSummaryProvider).value;

    return AsyncValueView<List<PlanCourse>>(
      value: ref.watch(myStudyPlanProvider),
      onRetry: () => ref.invalidate(myStudyPlanProvider),
      loading: const SkeletonList(itemHeight: 72),
      data: (courses) {
        if (courses.isEmpty) {
          return const EmptyView(
            icon: Icons.account_tree_outlined,
            title: 'لا توجد خطة دراسية',
            message: 'لم تُحدد مواد برنامجك بعد',
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(academicSummaryProvider);
            return ref.refresh(myStudyPlanProvider.future);
          },
          child: StudyPlanGrid<PlanCourse>(
            items: courses,
            yearOf: (c) => c.planYear,
            termOf: (c) => c.planTerm,
            creditsOf: (c) => c.credits,
            header: PlanSummary(
              courses: courses,
              earnedCredits: summary?.earnedCredits ?? 0,
              totalCredits: summary?.programTotalCredits,
              gpa: summary?.gpa,
            ),
            itemBuilder: (context, course) => PlanCourseTile(
              course: course,
              onTap: () => showPlanCourseDetails(context, course),
            ),
          ),
        );
      },
    );
  }
}
