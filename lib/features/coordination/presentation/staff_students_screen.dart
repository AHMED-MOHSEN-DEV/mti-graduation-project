import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_views.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/presentation/widgets/plan_courses_view.dart';
import '../../courses/presentation/widgets/plan_summary.dart';
import '../providers/coordination_providers.dart';
import '../../../core/l10n/l10n.dart';
import '../../transcript/presentation/transcript_screen.dart';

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
            return PlanCoursesView(
              courses: courses,
              summary: PlanSummary(
                courses: courses,
                earnedCredits: student?.earnedCredits ?? 0,
                totalCredits: student?.totalCredits,
                gpa: student?.gpa,
                onTranscript: () => openTranscript(context, studentId: studentId),
              ),
            );
          },
        ),
      ),
    );
  }
}
