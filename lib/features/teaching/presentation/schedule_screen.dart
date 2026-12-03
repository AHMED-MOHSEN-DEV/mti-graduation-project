import 'package:flutter/material.dart';

import '../../../core/theme/brand.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../courses/data/offered_section.dart';
import '../data/teaching_models.dart';
import '../providers/teaching_providers.dart';
import '../../../core/l10n/l10n.dart';

/// ميعاد في الجدول: الشعبة اللي ليها الميعاد.
class _Slot {
  const _Slot(this.section, this.meeting);

  final TeachingSection section;
  final Meeting meeting;
}

/// جدول عضو هيئة التدريس الأسبوعي: كل يوم فيه محاضرات بترتيب الوقت.
/// الأيام جنب بعض على الشاشات الواسعة، وتحت بعض على الموبايل.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<TeachingSection>>(
      value: ref.watch(teachingSectionsProvider),
      onRetry: () => ref.invalidate(teachingSectionsProvider),
      loading: const SkeletonList(itemHeight: 110),
      data: (sections) {
        final byDay = <int, List<_Slot>>{};
        for (final s in sections) {
          for (final m in s.meetings) {
            byDay.putIfAbsent(m.day, () => []).add(_Slot(s, m));
          }
        }
        if (byDay.isEmpty) {
          return EmptyView(
            icon: Icons.event_busy_outlined,
            title: context.l10n.noMeetings,
            message: context.l10n.noMeetingsHaveBeenSet,
          );
        }
        final days = byDay.keys.toList()..sort();

        return RefreshIndicator(
          onRefresh: () => ref.refresh(teachingSectionsProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final day in days)
                    _DayCard(
                      day: day,
                      slots: byDay[day]!
                        ..sort(
                          (a, b) => a.meeting.start.compareTo(b.meeting.start),
                        ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.slots});

  final int day;
  final List<_Slot> slots;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 420),
      child: Card(
        key: Key('day-$day'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(dayName(day), style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final slot in slots)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainerLow,
                    shape: Brand.shape(
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slot.section.code,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontFamily: AppTheme.monoFontFamily,
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        slot.section.title,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          '${slot.meeting.start}–${slot.meeting.end}',
                          meetingKindLabel(slot.meeting.kind),
                          if (slot.meeting.room != null &&
                              slot.meeting.room!.isNotEmpty)
                            slot.meeting.room!,
                          context.l10n.section2(slot.section.sectionNo),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
