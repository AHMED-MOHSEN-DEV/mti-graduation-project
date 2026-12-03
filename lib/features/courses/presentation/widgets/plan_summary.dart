import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';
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
    this.dense = false,
  });

  /// سطر واحد من غير شريط التقدم (فوق الشجرة، عشان تاخد أكبر مساحة).
  final bool dense;

  /// نفس الملخص بشكل مضغوط.
  PlanSummary get compact => PlanSummary(
    courses: courses,
    earnedCredits: earnedCredits,
    totalCredits: totalCredits,
    gpa: gpa,
    onTranscript: onTranscript,
    dense: true,
  );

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
    final percent = total == null || total == 0
        ? null
        : (earnedCredits / total).clamp(0, 1).toDouble();

    final stats = [
      _Stat(
        context.l10n.creditsEarned,
        total == null
            ? '$earnedCredits'
            : context.l10n.of3(earnedCredits, total),
        icon: Icons.task_alt,
        color: UiStatus.approved.color(context),
      ),
      if (total != null)
        _Stat(
          context.l10n.creditsRemaining,
          '${(total - earnedCredits).clamp(0, total)}',
          icon: Icons.flag_outlined,
          color: scheme.primary,
        ),
      _Stat(
        context.l10n.cumulativeGpa,
        gpa?.toStringAsFixed(2) ?? '—',
        icon: Icons.insights,
        color: context.brand.seal,
      ),
      _Stat(
        context.l10n.coursesPassed,
        '${progress.passedCourses}',
        icon: Icons.menu_book_outlined,
        color: scheme.tertiary,
      ),
      if (progress.registeredCourses > 0)
        _Stat(
          context.l10n.coursesRegisteredNow,
          '${progress.registeredCourses}',
          icon: Icons.assignment_outlined,
          color: UiStatus.inCart.color(context),
        ),
      if (progress.failedCourses > 0)
        _Stat(
          context.l10n.coursesFailed,
          '${progress.failedCourses}',
          icon: Icons.error_outline,
          color: UiStatus.rejected.color(context),
        ),
    ];

    if (dense) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            for (final (i, s) in stats.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: s),
            ],
            if (onTranscript != null) ...[
              const SizedBox(width: 12),
              OutlinedButton.icon(
                key: const Key('open-transcript'),
                onPressed: onTranscript,
                icon: const Icon(Icons.description_outlined),
                label: Text(context.l10n.transcriptOpen),
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // الأرقام جنب بعض على الشاشات العريضة، وبتلف على الموبايل
              LayoutBuilder(
                builder: (context, constraints) {
                  final perRow = constraints.maxWidth >= 900
                      ? stats.length
                      : constraints.maxWidth >= 520
                      ? 3
                      : 2;
                  final width =
                      (constraints.maxWidth - (perRow - 1) * 12) / perRow;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final s in stats) SizedBox(width: width, child: s),
                    ],
                  );
                },
              ),
              if (percent != null || onTranscript != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (percent != null) ...[
                      Expanded(
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 8,
                          color: UiStatus.approved.color(context),
                          backgroundColor: context.brand.paperSunken,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${(percent * 100).round()}%',
                        style: theme.textTheme.labelLarge,
                      ),
                    ] else
                      const Spacer(),
                    if (onTranscript != null) ...[
                      const SizedBox(width: 16),
                      OutlinedButton.icon(
                        key: const Key('open-transcript'),
                        onPressed: onTranscript,
                        icon: const Icon(Icons.description_outlined),
                        label: Text(context.l10n.transcriptOpen),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
    this.label,
    this.value, {
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // خانة في الكشف: ورقة بحد رفيع، وخط بلون المعلومة في أول السطر، والرقم بخط الكشوف
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 10),
      decoration: ShapeDecoration(
        color: context.brand.paperRaised,
        shape: Brand.shape(
          size: Brand.cutSmall + 3,
          side: BorderSide(color: context.brand.hairline),
        ),
      ),
      // في المساحة الضيقة الأيقونة بتختفي والرقم والعنوان ياخدوا العرض كله
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Container(width: Brand.ruleWidth, height: 34, color: color),
            const SizedBox(width: 10),
            if (constraints.maxWidth >= 140) ...[
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Brand.numeric(theme.textTheme.titleLarge).copyWith(
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      color: context.brand.ink,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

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
                  semanticLabel: p.passed
                      ? context.l10n.passed2
                      : context.l10n.notPassed,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CourseHeading(code: p.code, title: p.title),
                ),
                Text(
                  context.l10n.orHigher(p.minGrade),
                  style: theme.textTheme.labelSmall,
                ),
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
        final muted = theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );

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
                      course.isElective
                          ? context.l10n.elective
                          : context.l10n.compulsory,
                      planGroupLabel(
                        course.planYear,
                        course.planTerm,
                        course.phase,
                      ),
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
                  Text(
                    context.l10n.prerequisites2,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  PlanPrerequisitesList(course),
                  if (course.attempts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.yourAttempts,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    for (final a in course.attempts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(child: Text(a.semester)),
                            Text(
                              a.grade ?? context.l10n.notRecorded,
                              style: theme.textTheme.titleSmall,
                            ),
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
