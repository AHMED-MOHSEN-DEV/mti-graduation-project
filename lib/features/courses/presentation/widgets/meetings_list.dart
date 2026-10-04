import 'package:flutter/material.dart';

import '../../data/offered_section.dart';
import '../../../../core/l10n/l10n.dart';

/// مواعيد السكشن، كل ميعاد في سطر.
class MeetingsList extends StatelessWidget {
  const MeetingsList(this.meetings, {super.key});

  final List<Meeting> meetings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    if (meetings.isEmpty) {
      return Text(context.l10n.meetingsHaventBeenSetYet, style: style);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final m in meetings)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.schedule,
                      size: 14, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(m.label, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}
