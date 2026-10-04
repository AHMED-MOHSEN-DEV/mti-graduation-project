import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/semester_models.dart';
import '../providers/operations_providers.dart';
import 'widgets/semester_form_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// الفصول الدراسية: مواعيد كل فصل، وتحديد الفصل الحالي اللي التسجيل بيشتغل عليه.
class SemestersScreen extends ConsumerWidget {
  const SemestersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<SemesterRow>>(
      value: ref.watch(semesterRowsProvider),
      onRetry: () => ref.invalidate(semesterRowsProvider),
      loading: const SkeletonList(itemHeight: 120),
      data: (semesters) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const Key('new-semester'),
                style: AppTheme.primaryAction(context),
                onPressed: () => showSemesterFormDialog(context),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.newSemester),
              ),
            ),
          ),
          Expanded(
            child: semesters.isEmpty
                ? EmptyView(
                    icon: Icons.event_outlined,
                    title: context.l10n.noSemesters,
                    message: context.l10n.addASemesterAndMark,
                  )
                : RefreshIndicator(
                    onRefresh: () => ref.refresh(semesterRowsProvider.future),
                    child: ListView.separated(
                      key: const Key('semesters-list'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: semesters.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => _SemesterCard(
                        semesters[i],
                        onTap: () => showSemesterFormDialog(context, semester: semesters[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SemesterCard extends StatelessWidget {
  const _SemesterCard(this.semester, {required this.onTap});

  final SemesterRow semester;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final s = semester;

    return Card(
      margin: EdgeInsets.zero,
      color: s.isCurrent ? theme.colorScheme.secondaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${termLabel(s.term)} ${s.academicYear}',
                        style: theme.textTheme.titleMedium),
                  ),
                  if (s.isCurrent)
                    StatusBadge(UiStatus.approved, label: context.l10n.current2),
                  const SizedBox(width: 4),
                  const Icon(Icons.edit_outlined, size: 18),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(context.l10n.registrationOpens(formatDate(s.registrationOpens)), style: muted),
                  Text(context.l10n.classesStart(formatDate(s.startsOn)), style: muted),
                  Text(context.l10n.addDeadline(formatDate(s.addDeadline)), style: muted),
                  Text(context.l10n.dropDeadline(formatDate(s.dropDeadline)), style: muted),
                  Text(context.l10n.withdrawDeadline(formatDate(s.withdrawDeadline)), style: muted),
                  Text(context.l10n.semesterEnds(formatDate(s.endsOn)), style: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
