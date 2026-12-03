import 'package:flutter/material.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/l10n/l10n.dart';

/// بينفذ عملية تسجيل ويعرض نتيجتها في snackbar:
/// أخضر لو نجحت، وأحمر برسالة الرفض بالعربي لو اترفضت.
/// بيرجّع true لو العملية نجحت.
/// الـ [messages] بتغيّر رسالة كود معين في السياق ده.
Future<bool> runRegistrationAction(
  BuildContext context, {
  required Future<String> Function() action,
  required String successMessage,
  Map<String, String> messages = const {},
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final success = UiStatus.available.color(context);
  final failure = Theme.of(context).colorScheme.error;

  String code;
  try {
    code = await action();
  } catch (_) {
    _show(messenger, l10n.couldntReachTheServerPlease, failure);
    return false;
  }

  final ok = successCodes.contains(code);
  final message = switch (code) {
    'ok' => successMessage,
    _ => messages[code] ?? rejectionMessage(code),
  };
  _show(messenger, message, ok ? success : failure);
  return ok;
}

void _show(ScaffoldMessengerState messenger, String message, Color color) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
}

/// رسالة تأكيد. بترجّع true لو المستخدم وافق.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
  Widget? extra,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: extra == null
          ? Text(message)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(message), const SizedBox(height: 16), extra],
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          autofocus: true,
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
