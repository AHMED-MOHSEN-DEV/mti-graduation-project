import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// اختيار مادة من الكتالوج بالبحث. بيرجّع المادة أو null لو اتلغى.
/// [title] بيبدّل العنوان الافتراضي (اختيار مادة).
Future<CourseInfo?> showCoursePickerDialog(
  BuildContext context, {
  String? title,
}) => showDialog<CourseInfo>(
  context: context,
  builder: (context) => _CoursePickerDialog(title: title),
);

class _CoursePickerDialog extends ConsumerStatefulWidget {
  const _CoursePickerDialog({this.title});

  final String? title;

  @override
  ConsumerState<_CoursePickerDialog> createState() =>
      _CoursePickerDialogState();
}

class _CoursePickerDialogState extends ConsumerState<_CoursePickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title ?? context.l10n.chooseACourse2),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SizedBox(
        width: 460,
        height: 460,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                key: const Key('course-picker-search'),
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: context.l10n.searchByCourseCodeOr,
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: AsyncValueView<List<CourseInfo>>(
                value: ref.watch(catalogCoursesProvider),
                onRetry: () => ref.invalidate(catalogCoursesProvider),
                loading: const SkeletonList(itemHeight: 48),
                data: (courses) {
                  final shown = [
                    for (final c in courses)
                      if (c.matches(_query)) c,
                  ];
                  if (shown.isEmpty) {
                    return EmptyView(
                      icon: Icons.search_off,
                      title: context.l10n.noCourses,
                    );
                  }
                  return ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, i) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      title: CourseHeading(
                        code: shown[i].code,
                        title: shown[i].title,
                      ),
                      trailing: Text(
                        creditsLabel(shown[i].credits),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      onTap: () => Navigator.of(context).pop(shown[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}
