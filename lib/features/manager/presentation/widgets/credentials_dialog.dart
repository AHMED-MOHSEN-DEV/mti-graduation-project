import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';

/// بيعرض كود الدخول وكلمة السر المتولدة. كلمة السر بتتخزن مشفرة، فبتظهر هنا مرة واحدة بس.
Future<void> showCredentialsDialog(
  BuildContext context, {
  required String title,
  required String code,
  required String password,
  String? name,
}) =>
    showDialog<void>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);

        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (name != null) ...[
                  Text(name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                ],
                _CopyRow(label: 'الكود الجامعي', value: code),
                const SizedBox(height: 8),
                _CopyRow(label: 'كلمة السر', value: password),
                const SizedBox(height: 16),
                Text(
                  'كلمة السر بتظهر مرة واحدة فقط ولا يمكن استرجاعها لاحقًا. '
                  'انسخها أو اكتبها قبل الإغلاق، ولو ضاعت اعمل إعادة تعيين.',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('تم'),
            ),
          ],
        );
      },
    );

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                SelectableText(
                  value,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontFamily: AppTheme.monoFontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'نسخ',
            icon: const Icon(Icons.copy, size: 18),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: value));
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(
                    content: Text('تم النسخ'), duration: Duration(seconds: 1)));
            },
          ),
        ],
      ),
    );
  }
}
