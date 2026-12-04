import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/presentation/widgets/scope_banner.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/registration.dart';
import '../providers/registration_providers.dart';
import '../../../core/l10n/l10n.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = ref.watch(currentUserNameProvider).value;
    final mobile = context.isMobile;
    final stats = AsyncValueView<AcademicSummary>(
      value: ref.watch(academicSummaryProvider),
      onRetry: () => ref.invalidate(academicSummaryProvider),
      loading: const _StatsRow(
        children: [
          Skeleton(height: 108, radius: 12),
          Skeleton(height: 108, radius: 12),
          Skeleton(height: 108, radius: 12),
        ],
      ),
      data: (summary) => _StatsRow(
        children: [
          _StatCard(
            icon: Icons.insights,
            label: context.l10n.cumulativeGpa,
            value: summary.gpa?.toStringAsFixed(2) ?? '—',
            caption: summary.gpa == null
                ? context.l10n.noGpaYet
                : context.l10n.outOf400,
          ),
          _StatCard(
            icon: Icons.stairs_outlined,
            label: context.l10n.academicLevel,
            value: levelLabel(summary.level),
            caption: summary.level,
          ),
          _StatCard(
            icon: Icons.school_outlined,
            label: context.l10n.creditsEarned,
            value: summary.programTotalCredits == null
                ? '${summary.earnedCredits}'
                : context.l10n.of5(
                    summary.earnedCredits,
                    summary.programTotalCredits ?? 0,
                  ),
            progress:
                summary.programTotalCredits == null ||
                    summary.programTotalCredits == 0
                ? null
                : summary.earnedCredits / summary.programTotalCredits!,
          ),
        ],
      ),
    );
    final registration = AsyncValueView<Registration>(
      value: ref.watch(registrationProvider),
      onRetry: () => ref.invalidate(registrationProvider),
      loading: const Skeleton(height: 180, radius: 12),
      data: (registration) => _RegistrationCard(registration),
    );

    return RefreshIndicator(
      onRefresh: () => ref.read(registrationActionsProvider).refresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            name == null || name.isEmpty
                ? context.l10n.welcome
                : context.l10n.welcome2(name),
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          const StudentProgramNotice(),
          const SizedBox(height: 12),
          // على الموبايل: حالة التسجيل أول (دي اللي الطالب فاتح عشانها)، وبعدها الأرقام
          if (mobile) ...[
            registration,
            const SizedBox(height: 16),
            stats,
          ] else ...[
            stats,
            const SizedBox(height: 16),
            registration,
          ],
        ],
      ),
    );
  }
}

/// الكروت جنب بعض، أو تحت بعض على الموبايل.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      // أول كارتين جنب بعض، والباقي بعرض الشاشة
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[0]),
                const SizedBox(width: 12),
                Expanded(child: children[1]),
              ],
            ),
          ),
          for (final child in children.skip(2)) ...[
            const SizedBox(height: 12),
            child,
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: child),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: 10),
              ClipRect(
                child: LinearProgressIndicator(
                  value: progress!.clamp(0, 1),
                  minHeight: 6,
                ),
              ),
            ],
            if (caption != null && caption!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                caption!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  const _RegistrationCard(this.registration);

  final Registration registration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semester = registration.semester;
    final request = registration.request;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    if (semester == null) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(context.l10n.thereIsNoOpenSemester),
        ),
      );
    }

    final hasItems = registration.items.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.l10n.registrationStatus,
                  style: theme.textTheme.titleMedium,
                ),
                if (request == null ||
                    (request.status == RequestStatus.draft && !hasItems))
                  TagBadge(context.l10n.youHaventStartedRegistering)
                else
                  StatusBadge(
                    request.status.uiStatus,
                    label: request.status.label,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${termLabel(semester.term)} ${semester.academicYear}',
              style: muted,
            ),
            const SizedBox(height: 12),
            if (hasItems)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _InfoLine(
                  Icons.menu_book_outlined,
                  context.l10n.numberOfCoursesCredits(
                    registration.items.length,
                    registration.totalCredits,
                    registration.maxCredits == null
                        ? ''
                        : context.l10n.ofMaxSuffix(registration.maxCredits!),
                  ),
                ),
              ),
            _InfoLine(Icons.event_outlined, _deadlineText(semester)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: AppTheme.primaryAction(context),
                  onPressed: () => context.go('/student/courses'),
                  icon: const Icon(Icons.app_registration),
                  label: Text(context.l10n.registerYourCourses),
                ),
                if (hasItems)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () => context.go('/student/cart'),
                    icon: const Icon(Icons.assignment_outlined),
                    label: Text(context.l10n.viewTheRegistrationRequest),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// كام يوم فاضل على آخر موعد (للعرض بس؛ الداتابيز هي اللي بتقرر).
  static String _deadlineText(SemesterInfo semester) {
    final opens = semester.registrationOpens;
    final deadline = semester.addDeadline;

    if (opens != null && daysUntil(opens) > 0) {
      return tr.registrationOpensIn(
        daysLabel(daysUntil(opens)),
        formatDate(opens),
      );
    }
    if (deadline == null) return tr.theRegistrationDeadlineHasntBeen;

    final left = daysUntil(deadline);
    if (left < 0) return tr.theRegistrationPeriodEndedOn(formatDate(deadline));
    if (left == 0) return tr.todayIsTheLastDay2;
    return tr.leftUntilTheRegistrationDeadline(
      daysLabel(left),
      formatDate(deadline),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}
