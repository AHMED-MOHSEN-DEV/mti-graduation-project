import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/catalog_models.dart';
import '../../../../core/l10n/l10n.dart';

/// خانة مادة في جدول خطة البرنامج (للتعديل): الكود والاسم والساعات ونوعها.
class PlanEntryTile extends StatelessWidget {
  const PlanEntryTile({super.key, required this.entry, required this.onTap});

  final PlanEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final course = entry.course;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: Brand.shape(side: BorderSide(color: scheme.outlineVariant)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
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
                  if (entry.isElective)
                    TagBadge(entry.groupName ?? context.l10n.elective),
                  Text(
                    creditsLabel(course.credits),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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
