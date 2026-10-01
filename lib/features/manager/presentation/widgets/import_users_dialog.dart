import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/files/file_gateway.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../data/import_file.dart';
import '../../data/manager_models.dart';
import '../../providers/manager_providers.dart';

/// استيراد طلاب وموظفين من ملف CSV: اختيار الملف ← فحص ← استيراد ← حفظ كلمات السر.
/// الفحص والاستيراد في الداتابيز في transaction واحدة، فلو فيه صف غلط ولا حاجة بتتضاف.
Future<void> showImportUsersDialog(BuildContext context) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ImportUsersDialog(),
    );

class ImportUsersDialog extends ConsumerStatefulWidget {
  const ImportUsersDialog({super.key});

  @override
  ConsumerState<ImportUsersDialog> createState() => _ImportUsersDialogState();
}

class _ImportUsersDialogState extends ConsumerState<ImportUsersDialog> {
  String? _fileName;
  ParsedImport? _parsed;
  ImportReport? _report;
  bool _busy = false;
  String? _error;
  String? _notice;

  bool get _applied => _report?.applied ?? false;

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      final file = await ref
          .read(fileGatewayProvider)
          .pickTextFile(extensions: const ['csv', 'txt']);
      if (file == null) return;
      setState(() {
        _fileName = file.name;
        _parsed = parseUsersCsv(file.content);
        _report = null;
        _notice = null;
      });
    } catch (_) {
      setState(() => _error = 'تعذر فتح الملف');
    }
  }

  Future<void> _downloadTemplate() async {
    try {
      final saved = await ref.read(fileGatewayProvider).saveTextFile(
            fileName: 'users-template.csv',
            content: usersTemplateCsv(),
          );
      if (saved && mounted) setState(() => _notice = 'تم حفظ النموذج');
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر حفظ الملف');
    }
  }

  Future<void> _run({required bool dryRun}) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final report = await ref
          .read(accountActionsProvider)
          .importUsers(_parsed!.rows, dryRun: dryRun);
      if (!mounted) return;
      if (report.result != 'ok') {
        setState(() => _error = rejectionMessage(report.result));
      } else {
        setState(() => _report = report);
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر الاتصال بالخادم، حاول مرة أخرى');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _saveCredentials() async {
    final rows = [
      for (final r in _report!.rows)
        if (r.ok && r.password != null)
          (code: r.code, name: r.name, password: r.password!),
    ];
    try {
      final saved = await ref.read(fileGatewayProvider).saveTextFile(
            fileName: 'credentials.csv',
            content: credentialsCsv(rows),
          );
      if (saved && mounted) setState(() => _notice = 'تم حفظ بيانات الدخول');
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر حفظ الملف');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final parsed = _parsed;
    final report = _report;

    return AlertDialog(
      title: const Text('استيراد حسابات من ملف'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_applied) ...[
                Text(
                  'ملف CSV (يمكن حفظه من Excel) أول صف فيه أسماء الأعمدة: '
                  'code (الكود) و name (الاسم) مطلوبين، و program (كود البرنامج) '
                  'و advisor (كود المرشد) و phone و role و password اختيارية. '
                  'الطالب لازم يكون له program. لو سيبت password بتتولّد لكل حساب كلمة سر عشوائية.',
                  style: muted,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _pick,
                      icon: const Icon(Icons.upload_file),
                      label: Text(_fileName == null ? 'اختيار ملف' : 'تغيير الملف'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _downloadTemplate,
                      icon: const Icon(Icons.download),
                      label: const Text('تنزيل نموذج'),
                    ),
                  ],
                ),
              ],
              if (_fileName != null && !_applied) ...[
                const SizedBox(height: 12),
                Text(_fileName!,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.titleSmall),
                if (parsed?.error != null)
                  Text(parsed!.error!,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: UiStatus.rejected.color(context)))
                else if (parsed != null)
                  Text('${parsed.rows.length} صف', style: muted),
              ],
              if (report != null && !report.applied) ..._checkResult(context, report),
              if (report != null && report.applied) ..._appliedResult(context, report),
              if (_notice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_notice!,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: UiStatus.available.color(context))),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    key: const Key('import-error'),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: UiStatus.rejected.color(context)),
                  ),
                ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(_applied ? 'إغلاق' : 'إلغاء'),
        ),
        if (!_applied && parsed != null && parsed.ok) ...[
          if (report == null || !report.allValid)
            FilledButton(
              onPressed: _busy ? null : () => _run(dryRun: true),
              child: const Text('فحص الملف'),
            )
          else
            FilledButton(
              onPressed: _busy ? null : () => _run(dryRun: false),
              child: Text('استيراد ${report.total} حساب'),
            ),
        ],
        if (_applied)
          FilledButton.icon(
            onPressed: _saveCredentials,
            icon: const Icon(Icons.save_alt),
            label: const Text('حفظ بيانات الدخول'),
          ),
      ],
    );
  }

  /// نتيجة الفحص: سليم، أو قايمة الصفوف اللي فيها مشاكل.
  List<Widget> _checkResult(BuildContext context, ImportReport report) {
    final theme = Theme.of(context);

    if (report.allValid) {
      return [
        const SizedBox(height: 12),
        Text(
          'الملف سليم: ${report.total} حساب جاهز للاستيراد.',
          key: const Key('import-valid'),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: UiStatus.available.color(context)),
        ),
      ];
    }
    return [
      const SizedBox(height: 12),
      Text(
        '${report.failed} صف فيه مشاكل من ${report.total}. صحّح الملف واختاره تاني، '
        'ولا حاجة اتضافت.',
        key: const Key('import-invalid'),
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: UiStatus.rejected.color(context)),
      ),
      const SizedBox(height: 8),
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 220),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final r in report.errors)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Text('${r.row}', style: theme.textTheme.labelLarge),
                title: Text(rejectionMessage(r.result)),
                subtitle: Text(
                  [r.code, r.name].where((s) => s.isNotEmpty).join(' · '),
                  textDirection: TextDirection.ltr,
                ),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _appliedResult(BuildContext context, ImportReport report) {
    final theme = Theme.of(context);

    return [
      Text(
        'تم إضافة ${report.total} حساب.',
        key: const Key('import-applied'),
        style: theme.textTheme.titleMedium
            ?.copyWith(color: UiStatus.available.color(context)),
      ),
      const SizedBox(height: 4),
      Text(
        'كلمات السر بتظهر هنا مرة واحدة فقط. احفظ ملف بيانات الدخول قبل الإغلاق.',
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 240),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final r in report.rows)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: CourseHeading(code: r.code, title: r.name),
                trailing: SelectableText(
                  r.password ?? '',
                  textDirection: TextDirection.ltr,
                ),
              ),
          ],
        ),
      ),
    ];
  }
}
