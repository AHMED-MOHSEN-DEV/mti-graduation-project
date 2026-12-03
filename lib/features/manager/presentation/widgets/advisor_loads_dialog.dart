import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../data/manager_models.dart';
import '../../providers/manager_providers.dart';
import 'advisees_dialog.dart';

/// الإشراف الأكاديمي: كل دكتور معاه كام طالب وأقصى عدد ليه، وتوزيع الطلاب اللي من غير مرشد.
Future<void> showAdvisorLoadsDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _AdvisorLoadsDialog(),
);

class _AdvisorLoadsDialog extends ConsumerStatefulWidget {
  const _AdvisorLoadsDialog();

  @override
  ConsumerState<_AdvisorLoadsDialog> createState() =>
      _AdvisorLoadsDialogState();
}

class _AdvisorLoadsDialogState extends ConsumerState<_AdvisorLoadsDialog> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(context.l10n.advisingLoad),
      content: SizedBox(
        width: 560,
        height: 480,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.advisingLoadHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AsyncValueView<List<AdvisorLoad>>(
                value: ref.watch(advisorLoadsProvider),
                onRetry: () => ref.invalidate(advisorLoadsProvider),
                loading: const SkeletonList(count: 4, itemHeight: 56),
                data: (loads) => loads.isEmpty
                    ? EmptyView(
                        icon: Icons.supervisor_account_outlined,
                        title: context.l10n.noAdvisors,
                      )
                    : ListView.separated(
                        key: const Key('advisor-loads'),
                        itemCount: loads.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) => _LoadTile(
                          loads[i],
                          onTap: _busy
                              ? null
                              : () => showAdviseesDialog(context, loads[i]),
                          onEdit: _busy ? null : () => _editCapacity(loads[i]),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.close),
        ),
        FilledButton.icon(
          key: const Key('distribute-advisees'),
          onPressed: _busy ? null : _distribute,
          icon: const Icon(Icons.call_split),
          label: Text(context.l10n.distributeAdvisees),
        ),
      ],
    );
  }

  Future<void> _editCapacity(AdvisorLoad load) async {
    final l10n = context.l10n;
    final controller = TextEditingController(
      text: load.capacity?.toString() ?? '',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.setAdvisorCapacityTitle(load.fullName)),
        content: TextField(
          key: const Key('advisor-capacity'),
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: context.l10n.advisorCapacity,
            helperText: context.l10n.advisorCapacityHint,
            helperMaxLines: 2,
          ),
          onSubmitted: (_) => Navigator.of(context).pop(true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    final text = controller.text.trim();
    if (saved != true || !mounted) return;
    setState(() => _busy = true);
    await runRegistrationAction(
      context,
      action: () => ref
          .read(accountActionsProvider)
          .setAdvisorCapacity(load.advisorId, int.tryParse(text)),
      successMessage: l10n.advisorCapacitySaved,
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _distribute() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(accountActionsProvider);
    setState(() => _busy = true);
    try {
      final preview = await actions.distributeAdvisees(dryRun: true);
      if (!mounted) return;
      if (preview.result != 'ok' || preview.assigned == 0) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                preview.result == 'ok'
                    ? l10n.distributionNothing
                    : rejectionMessage(preview.result),
              ),
            ),
          );
        return;
      }
      final confirmed = await confirmAction(
        context,
        title: l10n.distributeAdvisees,
        message: l10n.distributionPreview(preview.assigned, preview.remaining),
        confirmLabel: l10n.applyDistribution,
        extra: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final r in preview.rows)
                  Text(
                    l10n.studentToAdvisor(r.student, r.advisor),
                    style: Brand.numeric(Theme.of(context).textTheme.bodySmall),
                  ),
              ],
            ),
          ),
        ),
      );
      if (!confirmed) return;
      final done = await actions.distributeAdvisees(dryRun: false);
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.distributionDone(done.assigned)),
            backgroundColor: UiStatus.available.color(context),
          ),
        );
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.couldntReachTheServerPlease)),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _LoadTile extends StatelessWidget {
  const _LoadTile(this.load, {this.onTap, this.onEdit});

  final AdvisorLoad load;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final capacity = load.capacity;
    final color = load.isFull
        ? UiStatus.warning.color(context)
        : UiStatus.available.color(context);
    return ListTile(
      key: Key('advisor-load-${load.universityCode}'),
      onTap: onTap,
      title: Text(load.fullName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [load.universityCode, ...load.programs].join(' · '),
            style: Brand.code(context),
          ),
          if (capacity != null && capacity > 0) ...[
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: (load.students / capacity).clamp(0, 1).toDouble(),
              minHeight: 6,
              color: color,
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            capacity == null
                ? context.l10n.advisorStudentsNoCapacity(load.students)
                : context.l10n.advisorStudentsOfCapacity(
                    load.students,
                    capacity,
                  ),
            style: Brand.numeric(
              theme.textTheme.bodyMedium,
            ).copyWith(color: capacity == null ? null : color),
          ),
          IconButton(
            key: Key('edit-capacity-${load.universityCode}'),
            tooltip: context.l10n.editCapacity,
            icon: const Icon(Icons.tune),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}
