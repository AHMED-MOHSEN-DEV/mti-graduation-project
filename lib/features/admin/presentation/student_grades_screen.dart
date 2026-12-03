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
import 'widgets/semester_grades_dialog.dart';
import '../../../core/l10n/l10n.dart';
import '../../transcript/presentation/transcript_screen.dart';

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
  Map<String, String> get _messages => {
    'not_found': context.l10n.thisGradeNoLongerExists,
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
        title: context.l10n.deleteGrade,
        message: context.l10n.theGradeInWillBe(course.code, change.semester.label),
        confirmLabel: context.l10n.delete,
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
          ? context.l10n.deletedTheGrade(course.code)
          : context.l10n.recordedIn(grade, course.code),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = adminStudentPlanProvider(widget.studentId);
    final plan = ref.watch(provider);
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
                    Text(student?.fullName ?? context.l10n.studentGrades2,
                        style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              if (_busy)
                const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5)),
              if (!_busy && (plan.value?.isNotEmpty ?? false))
                FilledButton.icon(
                  key: const Key('semester-grades'),
                  onPressed: () => showSemesterGradesDialog(
                    context,
                    studentId: widget.studentId,
                    courses: plan.value!,
                  ),
                  icon: const Icon(Icons.playlist_add_check),
                  label: Text(context.l10n.semGradesButton),
                ),
            ],
          ),
        ),
        Expanded(
          child: AsyncValueView<List<PlanCourse>>(
            value: plan,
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
                  onTranscript: () => openTranscript(context, studentId: widget.studentId),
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
