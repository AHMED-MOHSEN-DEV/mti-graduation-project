import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/course_heading.dart';
import '../../courses/presentation/widgets/meetings_list.dart';
import '../data/coordination_models.dart';
import 'widgets/program_timetable_view.dart';
import 'widgets/staff_sections_view.dart';
import '../../../core/l10n/l10n.dart';

/// الشعب والسعة للمنسق، أو جدول البرنامج الأسبوعي: قراءة بس، والضغط على شعبة بيعرض تفاصيلها.
class SectionsScreen extends StatelessWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void details(StaffSection s) => showSectionDetails(context, s);
    return SectionsOrTimetable(
      onTap: details,
      list: (header) => StaffSectionsView(header: header, onTap: details),
    );
  }
}

Future<void> showSectionDetails(BuildContext context, StaffSection section) {
  final theme = Theme.of(context);
  final muted = theme.textTheme.bodyMedium
      ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: CourseHeading(code: section.code, title: section.title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.section(section.sectionNo, creditsLabel(section.credits)), style: muted),
              const SizedBox(height: 12),
              _Row(context.l10n.instructor, section.instructorName ?? context.l10n.notAssignedYet),
              _Row(context.l10n.capacity, '${section.capacity}'),
              _Row(context.l10n.reserved, context.l10n.approved3(section.enrolledCount, section.confirmedCount)),
              _Row(context.l10n.waitlist, '${section.waitlistCount}'),
              const SizedBox(height: 12),
              Text(context.l10n.meetings, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              MeetingsList(section.meetings),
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
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              child: Text(label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
