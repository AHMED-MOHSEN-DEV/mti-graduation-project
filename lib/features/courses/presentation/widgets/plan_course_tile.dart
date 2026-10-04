import 'package:flutter/material.dart';

import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/plan_course.dart';
import '../../../../core/l10n/l10n.dart';

/// لون حالة المادة في الخطة. null = متبقية ولسه مش مطروحة (محايد).
UiStatus? planUiStatus(PlanCourse course) => switch (course.status) {
      PlanStatus.passed => UiStatus.approved,
      PlanStatus.registered => UiStatus.inCart,
      PlanStatus.failed => UiStatus.rejected,
      PlanStatus.remaining when !course.prereqsMet => UiStatus.locked,
      PlanStatus.remaining when course.offered => UiStatus.available,
      PlanStatus.remaining => null,
    };

String planStatusLabel(PlanCourse course) => switch (course.status) {
      PlanStatus.passed => tr.passed(course.grade ?? ''),
      PlanStatus.registered => tr.registeredThisTerm,
      PlanStatus.failed => tr.failed(course.grade ?? ''),
      PlanStatus.remaining when !course.prereqsMet => tr.locked,
      PlanStatus.remaining when course.offered => tr.availableToRegister,
      PlanStatus.remaining => tr.remaining,
    };

/// خانة مادة في جدول الخطة: الكود والاسم والساعات وحالة الطالب فيها.
class PlanCourseTile extends StatelessWidget {
  const PlanCourseTile({super.key, required this.course, this.onTap});

  final PlanCourse course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = planUiStatus(course);
    final accent = status?.color(context) ?? scheme.outlineVariant;

    return Material(
      color: status == UiStatus.approved
          ? status!.background(context)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: BorderDirectional(start: BorderSide(color: accent, width: 4)),
          ),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CourseHeading(code: course.code, title: course.title),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (status != null)
                    StatusBadge(status, label: planStatusLabel(course))
                  else
                    TagBadge(planStatusLabel(course)),
                  Text(
                    [
                      creditsLabel(course.credits),
                      if (course.isElective) context.l10n.elective,
                    ].join(' · '),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
