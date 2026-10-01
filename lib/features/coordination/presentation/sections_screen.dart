import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/course_heading.dart';
import '../../courses/presentation/widgets/meetings_list.dart';
import '../data/coordination_models.dart';
import 'widgets/staff_sections_view.dart';

/// الشعب والسعة للمنسق: قراءة بس، والضغط على شعبة بيعرض تفاصيلها.
class SectionsScreen extends StatelessWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffSectionsView(onTap: (s) => showSectionDetails(context, s));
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
              Text('شعبة ${section.sectionNo} · ${creditsLabel(section.credits)}', style: muted),
              const SizedBox(height: 12),
              _Row('المدرس', section.instructorName ?? 'لم يُعيَّن بعد'),
              _Row('السعة', '${section.capacity}'),
              _Row('المحجوز', '${section.enrolledCount} (منهم ${section.confirmedCount} معتمد)'),
              _Row('قائمة الانتظار', '${section.waitlistCount}'),
              const SizedBox(height: 12),
              Text('المواعيد', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              MeetingsList(section.meetings),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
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
