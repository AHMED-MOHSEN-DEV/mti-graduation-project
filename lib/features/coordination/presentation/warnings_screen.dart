import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../auth/data/user_role.dart';
import '../../auth/providers/auth_providers.dart';
import '../../registration/presentation/widgets/action_feedback.dart';
import '../data/coordination_models.dart';
import '../providers/coordination_providers.dart';
import '../../../core/l10n/l10n.dart';

/// الإنذارات الأكاديمية (معدل فصلي أقل من 2.0 في فصل رئيسي). الأدمن بس هو اللي يسجّلها بعد رصد الدرجات.
class WarningsScreen extends ConsumerStatefulWidget {
  const WarningsScreen({super.key});

  @override
  ConsumerState<WarningsScreen> createState() => _WarningsScreenState();
}

class _WarningsScreenState extends ConsumerState<WarningsScreen> {
  bool _busy = false;

  Future<void> _record(int semesterId, String label) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = UiStatus.available.color(context);
    final bad = Theme.of(context).colorScheme.error;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.recordWarningsFor(label),
      message: context.l10n.anAcademicWarningWillBe,
      confirmLabel: context.l10n.record,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      final count = await ref.read(coordinationActionsProvider).recordWarnings(semesterId);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(count == 0
              ? l10n.noNewWarnings
              : l10n.newWarningsWereRecorded(count)),
          backgroundColor: ok,
        ));
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(l10n.couldntRecordTheWarningsPlease),
            backgroundColor: bad));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(userRoleProvider).value;
    final canRecord = role == UserRole.admin || role == UserRole.systemManager;
    final semester = ref.watch(staffOverviewProvider).value?.semester;
    final warnings = staffWarningsProvider(null);
    final theme = Theme.of(context);

    return Column(
      children: [
        if (canRecord && semester != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const Key('record-warnings'),
                style: AppTheme.primaryAction(context),
                onPressed: _busy
                    ? null
                    : () => _record(semester.id,
                        '${termLabel(semester.term)} ${semester.academicYear}'),
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Icon(Icons.report_gmailerrorred_outlined),
                label: Text(context.l10n.recordWarningsForTheCurrent),
              ),
            ),
          ),
        Expanded(
          child: AsyncValueView<List<StaffWarning>>(
            value: ref.watch(warnings),
            onRetry: () => ref.invalidate(warnings),
            loading: const SkeletonList(itemHeight: 72),
            data: (items) {
              if (items.isEmpty) {
                return EmptyView(
                  icon: Icons.verified_user_outlined,
                  title: context.l10n.noAcademicWarnings,
                  message: context.l10n.noWarningHasBeenRecorded,
                );
              }
              return RefreshIndicator(
                onRefresh: () => ref.refresh(warnings.future),
                child: ListView.separated(
                  key: const Key('warnings-list'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final w = items[i];
                    return ListTile(
                      leading: Icon(Icons.report_gmailerrorred_outlined,
                          color: UiStatus.rejected.color(context)),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.universityCode,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontFamily: AppTheme.monoFontFamily,
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(w.fullName),
                        ],
                      ),
                      subtitle: Text('${termLabel(w.term)} ${w.academicYear} · ${w.programName}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(context.l10n.semesterGpa,
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                          Text(w.semesterGpa.toStringAsFixed(2),
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(color: UiStatus.rejected.color(context))),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
