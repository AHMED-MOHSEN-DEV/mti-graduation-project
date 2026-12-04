import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/offered_section.dart';
import 'meetings_list.dart';
import '../../../../core/l10n/l10n.dart';

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.section,
    required this.onTap,
    this.selected = false,
  });

  final OfferedSection section;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = section.uiStatus;
    final locked = status == UiStatus.locked;
    final meta = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Card(
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.35) : null,
      shape: Brand.shape(
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (locked) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(
                        Icons.lock,
                        size: 20,
                        color: status.color(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Opacity(
                      opacity: locked ? 0.7 : 1,
                      child: CourseHeading(
                        code: section.code,
                        title: section.title,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status, label: section.statusLabel),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(creditsLabel(section.credits), style: meta),
                  Text(context.l10n.section3(section.sectionNo), style: meta),
                  if (section.groupName != null)
                    Text(
                      context.l10n.sectionGroup(section.groupName!),
                      style: meta,
                    ),
                  Text(
                    section.remainingSeats == 0
                        ? context.l10n.noSeatsLeft
                        : context.l10n.left(seatsLabel(section.remainingSeats)),
                    style: meta,
                  ),
                  if (section.alreadyPassed) TagBadge(context.l10n.improvement),
                  if (section.onWaitlist)
                    StatusBadge(
                      UiStatus.warning,
                      label: context.l10n.onTheWaitlist,
                      showIcon: false,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              MeetingsList(section.meetings),
              if (section.hasConflict) ...[
                const SizedBox(height: 8),
                Row(
                  key: const Key('section-conflict'),
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: UiStatus.warning.color(context),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.l10n.conflictsWithCourses(
                          section.conflictsWith.join(context.l10n.csvListJoin),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: UiStatus.warning.color(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (!section.isMine &&
                  section.eligibility != null &&
                  !(section.hasConflict &&
                      section.eligibility == 'time_conflict')) ...[
                const SizedBox(height: 8),
                Text(
                  rejectionMessage(section.eligibility),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: status.color(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
