import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../auth/presentation/widgets/scope_banner.dart';
import '../data/coordination_models.dart';
import '../providers/coordination_providers.dart';
import '../../../core/l10n/l10n.dart';

/// نظرة عامة على الفصل الحالي: الطلبات في كل مرحلة، والطلاب، والشعب، والإنذارات.
/// الكروت اللي ليها صفحة بتفتحها (`$basePath/requests` و `$basePath/sections` و `$basePath/warnings`).
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key, required this.basePath, this.studentsPath});

  final String basePath;

  /// صفحة الطلاب لو الدور عنده واحدة.
  final String? studentsPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<StaffOverview>(
      value: ref.watch(staffOverviewProvider),
      onRetry: () => ref.invalidate(staffOverviewProvider),
      loading: const SkeletonList(count: 4, itemHeight: 110),
      data: (overview) => RefreshIndicator(
        onRefresh: () => ref.refresh(staffOverviewProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ScopeBanner(),
            _SemesterHeader(overview),
            const SizedBox(height: 16),
            _Section(
              title: context.l10n.registrationRequests,
              cards: [
                _Stat(
                  key: const Key('stat-pending-coordinator'),
                  icon: Icons.verified_outlined,
                  label: context.l10n.waitingForApproval,
                  value: overview.pendingCoordinator,
                  color: overview.pendingCoordinator > 0 ? UiStatus.pending : null,
                  onTap: () => context.go('$basePath/requests'),
                ),
                _Stat(
                  icon: Icons.person_search_outlined,
                  label: context.l10n.withAdvisors,
                  value: overview.pendingAdvisor,
                ),
                _Stat(
                  icon: Icons.check_circle_outline,
                  label: context.l10n.approved,
                  value: overview.approved,
                  color: UiStatus.approved,
                ),
                _Stat(
                  icon: Icons.cancel_outlined,
                  label: context.l10n.rejected2,
                  value: overview.rejected,
                  color: overview.rejected > 0 ? UiStatus.rejected : null,
                ),
                _Stat(
                  icon: Icons.edit_note,
                  label: context.l10n.unsubmittedDrafts,
                  value: overview.draft,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Section(
              title: context.l10n.sectionsAndCapacity,
              cards: [
                _Stat(
                  key: const Key('stat-sections'),
                  icon: Icons.view_list_outlined,
                  label: context.l10n.offeredSections,
                  value: overview.sectionsTotal,
                  onTap: () => context.go('$basePath/sections'),
                ),
                _Stat(
                  icon: Icons.block,
                  label: context.l10n.full,
                  value: overview.sectionsFull,
                  color: overview.sectionsFull > 0 ? UiStatus.warning : null,
                  onTap: () => context.go('$basePath/sections'),
                ),
                _Stat(
                  icon: Icons.warning_amber_outlined,
                  label: context.l10n.nearlyFull,
                  value: overview.sectionsNearlyFull,
                  color: overview.sectionsNearlyFull > 0 ? UiStatus.warning : null,
                ),
                _Stat(
                  icon: Icons.playlist_add_check,
                  label: context.l10n.onWaitlists,
                  value: overview.waitlist,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Section(
              title: context.l10n.students,
              cards: [
                _Stat(
                  key: const Key('stat-students'),
                  icon: Icons.groups_outlined,
                  label: context.l10n.totalStudents,
                  value: overview.studentsTotal,
                  onTap: studentsPath == null ? null : () => context.go(studentsPath!),
                ),
                _Stat(
                  icon: Icons.how_to_reg_outlined,
                  label: context.l10n.active,
                  value: overview.studentsActive,
                ),
                _Stat(
                  key: const Key('stat-warnings'),
                  icon: Icons.report_gmailerrorred_outlined,
                  label: context.l10n.academicWarnings2,
                  value: overview.warnings,
                  color: overview.warnings > 0 ? UiStatus.rejected : null,
                  onTap: () => context.go('$basePath/warnings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SemesterHeader extends StatelessWidget {
  const _SemesterHeader(this.overview);

  final StaffOverview overview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semester = overview.semester;

    if (semester == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.event_busy, color: UiStatus.warning.color(context)),
              const SizedBox(width: 12),
              Expanded(child: Text(context.l10n.thereIsNoCurrentSemester)),
            ],
          ),
        ),
      );
    }

    final deadline = semester.addDeadline;
    final left = deadline == null ? null : daysUntil(deadline);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${termLabel(semester.term)} ${semester.academicYear}',
                key: const Key('overview-semester'),
                style: theme.textTheme.titleLarge),
            if (deadline != null) ...[
              const SizedBox(height: 4),
              Text(
                left! < 0
                    ? context.l10n.theAddPeriodEndedOn(formatDate(deadline))
                    : left == 0
                        ? context.l10n.todayIsTheLastDay
                        : context.l10n.leftUntilTheAddDeadline(daysLabel(left), formatDate(deadline)),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.cards});

  final String title;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 12, runSpacing: 12, children: cards),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final int value;
  final UiStatus? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color?.color(context) ?? theme.colorScheme.primary;

    return SizedBox(
      width: 168,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: accent),
                const SizedBox(height: 8),
                Text('$value',
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: color == null ? null : accent)),
                Text(label,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
