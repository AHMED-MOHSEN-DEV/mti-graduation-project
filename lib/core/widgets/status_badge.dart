import 'package:flutter/material.dart';

import '../theme/brand.dart';
import '../theme/status_style.dart';

/// Badge صغير بلون الحالة. الـ [label] بيغيّر النص الافتراضي للحالة.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.label, this.showIcon = true});

  final UiStatus status;
  final String? label;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final color = status.color(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      // زي الختم: حد بلون الحالة وخلفية خفيفة، والركن مقصوص
      decoration: Brand.tint(color, size: Brand.cutSmall, alpha: 0.10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(status.icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label ?? status.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge محايد لمعلومة مش حالة (زي "تحسين").
class TagBadge extends StatelessWidget {
  const TagBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: Brand.tint(
        scheme.tertiary,
        size: Brand.cutSmall,
        alpha: 0.10,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: scheme.tertiary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
