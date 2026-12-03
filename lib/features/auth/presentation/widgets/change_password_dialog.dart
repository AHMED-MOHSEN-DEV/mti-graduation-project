import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/status_style.dart';
import '../../providers/auth_providers.dart';

/// أي حساب يغيّر كلمة سره بعد ما يكتب الحالية. بيرجّع true لو اتغيرت.
Future<bool> showChangePasswordDialog(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => const ChangePasswordDialog(),
    ) ??
    false;

class ChangePasswordDialog extends ConsumerStatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  ConsumerState<ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _again = TextEditingController();
  bool _busy = false;
  bool _show = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .changeMyPassword(current: _current.text, next: _next.text);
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

  Widget _field(
    TextEditingController controller,
    String key,
    String label, {
    String? Function(String?)? validator,
    bool last = false,
  }) => TextFormField(
    key: Key(key),
    controller: controller,
    obscureText: !_show,
    textDirection: TextDirection.ltr,
    autocorrect: false,
    enableSuggestions: false,
    textInputAction: last ? TextInputAction.done : TextInputAction.next,
    onFieldSubmitted: last ? (_) => _submit() : null,
    decoration: InputDecoration(labelText: label),
    validator: validator,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.changePassword),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(
                _current,
                'current-password',
                l10n.currentPassword,
                validator: (v) =>
                    (v ?? '').isEmpty ? l10n.enterThePassword : null,
              ),
              const SizedBox(height: 8),
              _field(
                _next,
                'new-password',
                l10n.newPasswordField,
                validator: (v) =>
                    (v ?? '').length < 6 ? l10n.passwordMinLength : null,
              ),
              const SizedBox(height: 8),
              _field(
                _again,
                'confirm-password',
                l10n.confirmNewPassword,
                last: true,
                validator: (v) =>
                    v != _next.text ? l10n.passwordsDontMatch : null,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _show,
                onChanged: (v) => setState(() => _show = v ?? false),
                title: Text(l10n.showSavedPassword),
              ),
              Text(
                l10n.changePasswordNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    key: const Key('change-password-error'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: UiStatus.rejected.color(context),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('change-password-submit'),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
