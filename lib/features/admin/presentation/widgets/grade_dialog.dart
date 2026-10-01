import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/course_heading.dart';
import '../../../courses/data/plan_course.dart';
import '../../../courses/presentation/widgets/plan_summary.dart';
import '../../data/grade_models.dart';
import '../../providers/admin_providers.dart';

/// اللي الأدمن اختاره: رصد درجة في فصل، أو حذف درجة فصل ([grade] = null).
typedef GradeChange = ({SemesterOption semester, String? grade});

/// درجات الطالب في مادة واحدة: المحاولات السابقة + رصد درجة جديدة.
Future<GradeChange?> showGradeDialog(BuildContext context, PlanCourse course) =>
    showDialog<GradeChange>(
      context: context,
      builder: (context) => _GradeDialog(course),
    );

class _GradeDialog extends ConsumerStatefulWidget {
  const _GradeDialog(this.course);

  final PlanCourse course;

  @override
  ConsumerState<_GradeDialog> createState() => _GradeDialogState();
}

class _GradeDialogState extends ConsumerState<_GradeDialog> {
  int? _semesterId;
  String? _grade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final course = widget.course;
    final semesters =
        ref.watch(semestersProvider).value ?? const <SemesterOption>[];
    final grades = ref.watch(allGradesProvider).value ?? const <String>[];

    // الافتراضي آخر فصل خلص (درجات الفصل الحالي لسه مطلعتش غالبًا)
    final semester = semesters.where((s) => s.id == _semesterId).firstOrNull ??
        semesters.where((s) => !s.isCurrent).firstOrNull ??
        semesters.firstOrNull;
    SemesterOption? semesterOf(PlanAttempt a) =>
        semesters.where((s) => s.id == a.semesterId).firstOrNull;

    return AlertDialog(
      title: CourseHeading(code: course.code, title: course.title),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('الدرجات المرصودة', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              if (course.attempts.isEmpty)
                Text(
                  'لم تُرصد درجات لهذه المادة',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              else
                for (final a in course.attempts)
                  Row(
                    children: [
                      Expanded(child: Text(a.semester)),
                      Text(a.grade ?? 'لم تُرصد',
                          style: theme.textTheme.titleSmall),
                      IconButton(
                        tooltip: 'حذف الدرجة',
                        color: theme.colorScheme.error,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: semesterOf(a) == null
                            ? null
                            : () => Navigator.of(context)
                                .pop((semester: semesterOf(a)!, grade: null)),
                      ),
                    ],
                  ),
              const SizedBox(height: 16),
              Text('رصد درجة', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                key: const Key('grade-semester'),
                initialValue: semester?.id,
                isExpanded: true,
                decoration: const InputDecoration(
                    labelText: 'الفصل الدراسي', isDense: true),
                onChanged: (id) => setState(() => _semesterId = id),
                items: [
                  for (final s in semesters)
                    DropdownMenuItem(value: s.id, child: Text(s.label)),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('grade-letter'),
                initialValue: _grade,
                isExpanded: true,
                decoration:
                    const InputDecoration(labelText: 'التقدير', isDense: true),
                onChanged: (g) => setState(() => _grade = g),
                items: [
                  for (final g in grades)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
              ),
              const SizedBox(height: 16),
              Text('المتطلبات السابقة', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              PlanPrerequisitesList(course),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: semester == null || _grade == null
              ? null
              : () => Navigator.of(context)
                  .pop((semester: semester, grade: _grade)),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
