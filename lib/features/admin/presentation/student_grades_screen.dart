import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/study_plan_grid.dart';
import '../../courses/data/plan_course.dart';
import '../../courses/presentation/widgets/plan_course_tile.dart';
import '../../courses/presentation/widgets/plan_summary.dart';
import '../../registration/presentation/widgets/action_feedback.dart';
import '../providers/admin_providers.dart';
import 'widgets/grade_dialog.dart';

/// درجات طالب واحد على جدول خطته. الضغط على مادة بيفتح رصد الدرجة.
class StudentGradesScreen extends ConsumerStatefulWidget {
  const StudentGradesScreen({super.key, required this.studentId});

  final String studentId;

  @override
  ConsumerState<StudentGradesScreen> createState() =>
      _StudentGradesScreenState();
}

class _StudentGradesScreenState extends ConsumerState<StudentGradesScreen> {
  bool _busy = false;

  // `not_found` هنا معناها إن الدرجة اتحذفت من مكان تاني
  static const _messages = {
    'not_found': 'هذه الدرجة لم تعد موجودة، تم تحديث الجدول',
  };

  Future<void> _edit(PlanCourse course) async {
    if (_busy) return;
    final change = await showGradeDialog(context, course);
    if (change == null || !mounted) return;

    final actions = ref.read(gradeActionsProvider);
    final grade = change.grade;
    if (grade == null) {
      final confirmed = await confirmAction(
        context,
        title: 'حذف درجة',
        message: 'سيتم حذف درجة ${course.code} في ${change.semester.label}، '
            'وسيُعاد حساب معدل الطالب وساعاته.',
        confirmLabel: 'حذف',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() => _busy = true);
    await runRegistrationAction(
      context,
      messages: _messages,
      action: () => grade == null
          ? actions.deleteGrade(
              widget.studentId, course.courseId, change.semester.id)
          : actions.setGrade(
              widget.studentId, course.courseId, change.semester.id, grade),
      successMessage: grade == null
          ? 'تم حذف درجة ${course.code}'
          : 'تم رصد $grade في ${course.code}',
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = adminStudentPlanProvider(widget.studentId);
    final student = ref
        .watch(adminStudentsProvider)
        .value
        ?.where((s) => s.id == widget.studentId)
        .firstOrNull;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
          child: Row(
            children: [
              const BackButton(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student?.universityCode ?? '',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: AppTheme.monoFontFamily,
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(student?.fullName ?? 'درجات الطالب',
                        style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              if (_busy)
                const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5)),
            ],
          ),
        ),
        Expanded(
          child: AsyncValueView<List<PlanCourse>>(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            loading: const SkeletonList(itemHeight: 72),
            data: (courses) {
              if (courses.isEmpty) {
                return const EmptyView(
                  icon: Icons.account_tree_outlined,
                  title: 'لا توجد خطة دراسية لهذا الطالب',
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
                ),
                itemBuilder: (context, course) => PlanCourseTile(
                  course: course,
                  onTap: () => _edit(course),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
