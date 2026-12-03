import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../data/prerequisite_models.dart';
import '../../providers/admin_providers.dart';
import '../../../../core/l10n/l10n.dart';

typedef NewPrerequisite = ({PrerequisiteCandidate course, String minGrade});

/// بيختار مادة تبقى متطلب سابق لـ [course] والتقدير المطلوب فيها.
/// المواد اللي مينفعش تتضاف (موجودة بالفعل أو هتعمل دايرة) بتظهر مقفولة ومعاها السبب.
Future<NewPrerequisite?> showAddPrerequisiteDialog(
  BuildContext context,
  CoursePrerequisites course,
) => showDialog<NewPrerequisite>(
  context: context,
  builder: (context) => _AddPrerequisiteDialog(course),
);

class _AddPrerequisiteDialog extends ConsumerStatefulWidget {
  const _AddPrerequisiteDialog(this.course);

  final CoursePrerequisites course;

  @override
  ConsumerState<_AddPrerequisiteDialog> createState() =>
      _AddPrerequisiteDialogState();
}

class _AddPrerequisiteDialogState
    extends ConsumerState<_AddPrerequisiteDialog> {
  String _query = '';
  String? _grade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = prerequisiteCandidatesProvider((
      widget.course.courseId,
      widget.course.programId,
    ));
    final grades = ref.watch(passingGradesProvider).value ?? const <String>[];
    // أقل تقدير نجاح هو الافتراضي
    final grade = _grade ?? grades.lastOrNull;

    return AlertDialog(
      title: Text(context.l10n.addAPrerequisiteFor(widget.course.code)),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SizedBox(
        width: 480,
        height: 520,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchByCourseCodeOr,
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    key: const Key('new-prerequisite-grade'),
                    value: grade,
                    hint: Text(context.l10n.grade),
                    onChanged: (value) => setState(() => _grade = value),
                    items: [
                      for (final g in grades)
                        DropdownMenuItem(value: g, child: Text(g)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  context.l10n.theGradeIsTheMinimum,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: AsyncValueView<List<PrerequisiteCandidate>>(
                value: ref.watch(provider),
                onRetry: () => ref.invalidate(provider),
                loading: const SkeletonList(itemHeight: 48),
                data: (candidates) {
                  final shown = [
                    for (final c in candidates)
                      if (c.reason != 'same_course' && c.matches(_query)) c,
                  ];
                  if (shown.isEmpty) {
                    return EmptyView(
                      icon: Icons.search_off,
                      title: context.l10n.noResults,
                    );
                  }
                  return ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final c = shown[i];
                      return ListTile(
                        enabled: c.allowed && grade != null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                        ),
                        title: CourseHeading(code: c.code, title: c.title),
                        subtitle: c.allowed
                            ? null
                            : Text(_reasonLabel(c.reason)),
                        trailing: Icon(
                          c.allowed ? Icons.add : Icons.lock_outline,
                          size: 20,
                        ),
                        onTap: () => Navigator.of(
                          context,
                        ).pop((course: c, minGrade: grade!)),
                      );
                    },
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

String _reasonLabel(String? reason) => switch (reason) {
  'already_exists' => tr.alreadyAPrerequisite,
  'cycle_detected' => tr.dependsOnThisCourseCircular,
  _ => rejectionMessage(reason),
};
