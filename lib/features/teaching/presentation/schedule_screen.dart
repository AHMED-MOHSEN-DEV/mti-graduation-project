import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/period_timetable.dart';
import '../data/teaching_models.dart';
import '../providers/teaching_providers.dart';

/// جدول الدكتور الأسبوعي بشكل جداول الكلية: الأيام اللي فيها محاضرات صفوف، والفترات أعمدة.
/// على الموبايل الأيام في tabs.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<TeachingSection>>(
      value: ref.watch(teachingSectionsProvider),
      onRetry: () => ref.invalidate(teachingSectionsProvider),
      loading: const SkeletonList(itemHeight: 110),
      data: (sections) {
        final entries = [
          for (final s in sections)
            for (final m in s.meetings)
              TimetableEntry(
                day: m.day,
                start: m.start,
                end: m.end,
                kind: m.kind,
                code: s.code,
                title: s.title,
                room: m.room,
                group: context.l10n.section2(s.sectionNo),
              ),
        ];
        if (entries.isEmpty) {
          return EmptyView(
            icon: Icons.event_busy_outlined,
            title: context.l10n.noMeetings,
            message: context.l10n.noMeetingsHaveBeenSet,
          );
        }
        return PeriodTimetable(entries: entries, alwaysShowWeek: false);
      },
    );
  }
}
