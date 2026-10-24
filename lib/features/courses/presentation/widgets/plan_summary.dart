import 'package:flutter/material.dart';

import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../data/plan_course.dart';
import 'plan_course_tile.dart';
import '../../../../core/l10n/l10n.dart';

/// ملخص التقدم فوق جدول الخطة: الساعات المجتازة والمتبقية والمعدل.
/// الأرقام جاية من الداتابيز (الملخص الأكاديمي)، وهنا عرض بس.
class PlanSummary extends StatelessWidget {
  const PlanSummary({
    super.key,
    required this.courses,
    required this.earnedCredits,
    this.totalCredits,
    this.gpa,
    this.onTranscript,
  });

  final List<PlanCourse> courses;
  final int earnedCredits;
  final int? totalCredits;
  final double? gpa;

  /// زرار "كشف الدرجات" تحت الملخص (لو اتحدد).
  final VoidCallback? onTranscript;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = PlanProgress(courses);
    final total = totalCredits;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              _Stat(
                context.l10n.creditsEarned,
                total == null ? '$earnedCredits' : context.l10n.of3(earnedCredits, total),
              ),
              if (total != null)
                _Stat(context.l10n.creditsRemaining,
                    '${(total - earnedCredits).clamp(0, total)}'),
              _Stat(context.l10n.cumulativeGpa, gpa?.toStringAsFixed(2) ?? '—'),
              _Stat(context.l10n.coursesPassed, '${progress.passedCourses}'),
              if (progress.registeredCourses > 0)
                _Stat(context.l10n.coursesRegisteredNow, '${progress.registeredCourses}'),
              if (progress.failedCourses > 0)
                _Stat(context.l10n.coursesFailed, '${progress.failedCourses}',
                    color: UiStatus.rejected.color(context)),
            ],
          ),
          if (total != null && total > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (earnedCredits / total).clamp(0, 1).toDouble(),
                minHeight: 8,
                color: UiStatus.approved.color(context),
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
          if (onTranscript != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                key: const Key('open-transcript'),
                onPressed: onTranscript,
                icon: const Icon(Icons.description_outlined),
                label: Text(context.l10n.transcriptOpen),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(value,
            style: theme.textTheme.titleLarge?.copyWith(color: color)),
      ],
    );
  }
}

/// المتطلبات السابقة للمادة، ومع كل واحد هل الطالب حققه.
class PlanPrerequisitesList extends StatelessWidget {
  const PlanPrerequisitesList(this.course, {super.key});

  final PlanCourse course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    if (course.prerequisites.isEmpty) {
      return Text(context.l10n.noPrerequisites2, style: muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in course.prerequisites)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(
                  p.passed ? Icons.check_circle : Icons.cancel,
                  size: 20,
                  color: (p.passed ? UiStatus.available : UiStatus.rejected)
                      .color(context),
                  semanticLabel: p.passed ? context.l10n.passed2 : context.l10n.notPassed,
                ),
                const SizedBox(width: 10),
                Expanded(child: CourseHeading(code: p.code, title: p.title)),
                Text(context.l10n.orHigher(p.minGrade),
                    style: theme.textTheme.labelSmall),
              ],
            ),
          ),
      ],
    );
  }
}

/// تفاصيل مادة من الخطة للطالب: حالتها، متطلباتها، ومحاولاته فيها.
Future<void> showPlanCourseDetails(BuildContext context, PlanCourse course) =>
    showDialog<void>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final muted = theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

        return AlertDialog(
          title: CourseHeading(code: course.code, title: course.title),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    [
                      planStatusLabel(course),
                      creditsLabel(course.credits),
                      course.isElective ? context.l10n.elective : context.l10n.compulsory,
                      planGroupLabel(
                          course.planYear, course.planTerm, course.phase),
                    ].join(' · '),
                    style: muted,
                  ),
                  if (course.status == PlanStatus.remaining &&
                      course.prereqsMet &&
                      !course.offered) ...[
                    const SizedBox(height: 6),
                    Text(context.l10n.notOfferedThisTerm, style: muted),
                  ],
                  const SizedBox(height: 16),
                  Text(context.l10n.prerequisites2, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  PlanPrerequisitesList(course),
                  if (course.attempts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(context.l10n.yourAttempts, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    for (final a in course.attempts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(child: Text(a.semester)),
                            Text(a.grade ?? context.l10n.notRecorded,
                                style: theme.textTheme.titleSmall),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.close),
            ),
          ],
        );
      },
    );
