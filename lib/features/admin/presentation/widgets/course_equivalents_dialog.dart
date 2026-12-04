import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../manager/presentation/widgets/course_picker_dialog.dart';
import '../../data/semester_models.dart';
import '../../providers/operations_providers.dart';

/// معادلة المواد: مادة لائحة قديمة بتحضر مع شعب مادة اللائحة الجديدة في نفس الجدول (`admin_set_course_equivalent`).
/// الربط الموجود (وفك الربط)، واقتراحات بتشابه الاسم بتتأكد واحد واحد، وربط يدوي بمادتين من الكتالوج.
Future<void> showCourseEquivalentsDialog(BuildContext context) =>
    showDialog<void>(
      context: context,
      builder: (context) => const CourseEquivalentsDialog(),
    );

class CourseEquivalentsDialog extends ConsumerStatefulWidget {
  const CourseEquivalentsDialog({super.key});

  @override
  ConsumerState<CourseEquivalentsDialog> createState() =>
      _CourseEquivalentsDialogState();
}

class _CourseEquivalentsDialogState
    extends ConsumerState<CourseEquivalentsDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _set(int courseId, int? taughtWith) async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final code = await ref
          .read(operationsActionsProvider)
          .setCourseEquivalent(courseId, taughtWith);
      if (code != 'ok') _error = rejectionMessage(code);
    } catch (_) {
      _error = l10n.couldntReachTheServerPlease;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _linkManually() async {
    final l10n = context.l10n;
    final follower = await showCoursePickerDialog(
      context,
      title: l10n.chooseLinkedCourse,
    );
    if (follower == null || !mounted) return;
    final host = await showCoursePickerDialog(
      context,
      title: l10n.chooseHostCourse,
    );
    if (host == null || !mounted) return;
    await _set(follower.id, host.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final linked = ref.watch(courseEquivalentsProvider);
    final suggestions = ref.watch(equivalenceSuggestionsProvider);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(text, style: theme.textTheme.titleSmall),
    );

    return AlertDialog(
      title: Text(l10n.courseEquivalentsTitle),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.courseEquivalentsHelp,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    key: const Key('equivalents-error'),
                    style: TextStyle(color: UiStatus.rejected.color(context)),
                  ),
                ),
              heading(l10n.linkedCoursesTitle),
              AsyncValueView<List<CourseEquivalent>>(
                value: linked,
                onRetry: () => ref.invalidate(courseEquivalentsProvider),
                loading: const SizedBox(
                  height: 60,
                  child: Center(child: CircularProgressIndicator()),
                ),
                data: (rows) => rows.isEmpty
                    ? Text(
                        l10n.noCourseEquivalents,
                        style: theme.textTheme.bodyMedium,
                      )
                    : Column(
                        children: [
                          for (final e in rows)
                            _PairRow(
                              key: Key('linked-${e.courseId}'),
                              pair: e,
                              detail: l10n.linkedSectionsCount(
                                e.linkedSections,
                              ),
                              action: TextButton.icon(
                                key: Key('unlink-${e.courseId}'),
                                onPressed: _busy
                                    ? null
                                    : () => _set(e.courseId, null),
                                icon: const Icon(Icons.link_off, size: 18),
                                label: Text(l10n.unlinkCoursesAction),
                              ),
                            ),
                        ],
                      ),
              ),
              heading(l10n.equivalenceSuggestionsTitle),
              AsyncValueView<List<CourseEquivalent>>(
                value: suggestions,
                onRetry: () => ref.invalidate(equivalenceSuggestionsProvider),
                loading: const SizedBox(
                  height: 60,
                  child: Center(child: CircularProgressIndicator()),
                ),
                data: (rows) => rows.isEmpty
                    ? Text(
                        l10n.noEquivalenceSuggestions,
                        style: theme.textTheme.bodyMedium,
                      )
                    : Column(
                        children: [
                          for (final e in rows)
                            _PairRow(
                              key: Key('suggestion-${e.courseId}'),
                              pair: e,
                              detail: l10n.matchScore(
                                ((e.score ?? 0) * 100).round(),
                              ),
                              action: FilledButton.tonalIcon(
                                key: Key('link-${e.courseId}'),
                                onPressed: _busy
                                    ? null
                                    : () => _set(e.courseId, e.taughtWith),
                                icon: const Icon(Icons.link, size: 18),
                                label: Text(l10n.linkCoursesAction),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          key: const Key('link-manually'),
          onPressed: _busy ? null : _linkManually,
          icon: const Icon(Icons.add_link),
          label: Text(l10n.linkCoursesManually),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

/// سطر: المادة (ولايحتها) ← بتحضر مع ← المادة الأصل (ولايحتها)، وتفصيلة وزرار.
class _PairRow extends StatelessWidget {
  const _PairRow({
    super.key,
    required this.pair,
    required this.detail,
    required this.action,
  });

  final CourseEquivalent pair;
  final String detail;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget course(String code, String title, String? regulations) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CourseHeading(code: code, title: title),
        if (regulations != null) Text(regulations, style: muted),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: Brand.panel(context),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 200,
            child: course(pair.code, pair.title, pair.regulations),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.taughtWithLabel, style: muted),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back
                    : Icons.arrow_forward,
                size: 18,
                color: muted?.color,
              ),
            ],
          ),
          SizedBox(
            width: 200,
            child: course(pair.withCode, pair.withTitle, pair.withRegulations),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(detail, style: muted),
              action,
            ],
          ),
        ],
      ),
    );
  }
}
