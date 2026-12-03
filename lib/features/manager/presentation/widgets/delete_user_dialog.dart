import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../data/manager_models.dart';
import '../../providers/manager_providers.dart';

/// حذف حساب بتنبيه ⚠️: بيعرض اللي هيتمسح أو يتأثر، والحذف مش بيتفعل غير لما يتكتب كود الحساب.
/// بيرجّع true لو الحساب اتحذف.
Future<bool> showDeleteUserDialog(
  BuildContext context,
  ManagedUser user,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteUserDialog(user: user),
    ) ??
    false;

class _DeleteUserDialog extends ConsumerStatefulWidget {
  const _DeleteUserDialog({required this.user});

  final ManagedUser user;

  @override
  ConsumerState<_DeleteUserDialog> createState() => _DeleteUserDialogState();
}

class _DeleteUserDialogState extends ConsumerState<_DeleteUserDialog> {
  final _confirm = TextEditingController();
  late Future<DeleteImpact> _impact = ref
      .read(accountActionsProvider)
      .deleteImpact(widget.user.id);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  bool get _matches => _confirm.text.trim() == widget.user.universityCode;

  Future<void> _delete() async {
    if (_busy || !_matches) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(accountActionsProvider)
          .deleteUser(widget.user.id, _confirm.text.trim());
      if (!mounted) return;
      if (result == 'ok') {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _error = rejectionMessage(result));
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.couldntReachTheServerPlease);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final danger = UiStatus.rejected.color(context);
    final l10n = context.l10n;

    return AlertDialog(
      key: const Key('delete-user-dialog'),
      icon: Icon(Icons.warning_amber_rounded, color: danger, size: 36),
      title: Text(l10n.deleteAccountTitle(widget.user.fullName)),
      content: SizedBox(
        width: 440,
        child: FutureBuilder<DeleteImpact>(
          future: _impact,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.couldntReachTheServerPlease),
                  TextButton(
                    onPressed: () => setState(() {
                      _impact = ref
                          .read(accountActionsProvider)
                          .deleteImpact(widget.user.id);
                    }),
                    child: Text(l10n.tryAgain),
                  ),
                ],
              );
            }
            final impact = snapshot.data;
            if (impact == null) {
              return const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (!impact.ok) {
              return Text(
                rejectionMessage(impact.result),
                key: const Key('delete-blocked'),
                style: theme.textTheme.bodyLarge?.copyWith(color: danger),
              );
            }
            final lines = [
              if (impact.grades > 0) l10n.deleteImpactGrades(impact.grades),
              if (impact.enrollments > 0)
                l10n.deleteImpactEnrollments(impact.enrollments),
              if (impact.requests > 0)
                l10n.deleteImpactRequests(impact.requests),
              if (impact.warnings > 0)
                l10n.deleteImpactWarnings(impact.warnings),
              if (impact.advisees > 0)
                l10n.deleteImpactAdvisees(impact.advisees),
              if (impact.sections > 0)
                l10n.deleteImpactSections(impact.sections),
              if (impact.pendingReview > 0)
                l10n.deleteImpactPendingReview(impact.pendingReview),
              if (impact.reviewed > 0)
                l10n.deleteImpactReviewed(impact.reviewed),
            ];
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(Brand.space3),
                    decoration: Brand.tint(danger),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.deleteAccountWarning,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (lines.isEmpty)
                          Text(l10n.deleteImpactNothing)
                        else
                          for (final line in lines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('• $line'),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.typeCodeToConfirm(widget.user.universityCode)),
                  TextField(
                    key: const Key('delete-confirm-code'),
                    controller: _confirm,
                    autofocus: true,
                    textDirection: TextDirection.ltr,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _delete(),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        key: const Key('delete-error'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: danger,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          key: const Key('delete-user-confirm'),
          style: FilledButton.styleFrom(backgroundColor: danger),
          onPressed: _busy || !_matches ? null : _delete,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Icon(Icons.delete_forever_outlined),
          label: Text(l10n.deleteForever),
        ),
      ],
    );
  }
}
