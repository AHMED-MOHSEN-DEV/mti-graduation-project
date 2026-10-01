import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// كود المادة بخط monospace صغير فوق اسمها.
class CourseHeading extends StatelessWidget {
  const CourseHeading({
    super.key,
    required this.code,
    required this.title,
    this.large = false,
  });

  final String code;
  final String title;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          code,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: AppTheme.monoFontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          title,
          style:
              large ? theme.textTheme.titleLarge : theme.textTheme.titleMedium,
        ),
      ],
    );
  }
}
