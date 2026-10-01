import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_gateway.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../data/export_file.dart';
import '../data/import_file.dart';
import '../providers/manager_providers.dart';
import 'widgets/import_dialog.dart';

/// نقل البيانات: تصدير نسخة كاملة أو ملفات CSV، واستيراد نسخة أو ملفات.
/// الاستخدام الأساسي: تنقل بيانات الجامعة كلها لنسخة تانية من النظام، أو تدخل بيانات من Excel.
class DataScreen extends ConsumerStatefulWidget {
  const DataScreen({super.key});

  @override
  ConsumerState<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends ConsumerState<DataScreen> {
  bool _busy = false;

  static String _today() {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  /// بيجيب الأقسام من الداتابيز ويحوّلها لنص الملف ويحفظه.
  Future<void> _export({
    required List<String> sections,
    required String fileName,
    required String Function(Map<String, dynamic> data) build,
    String mimeType = 'text/csv',
    bool bom = true,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = UiStatus.available.color(context);
    final bad = Theme.of(context).colorScheme.error;
    final files = ref.read(fileGatewayProvider);
    setState(() => _busy = true);

    void show(String message, Color color) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));

    try {
      final data = await ref.read(dataActionsProvider).export(sections);
      final saved = await files.saveTextFile(
        fileName: fileName,
        content: build(data),
        mimeType: mimeType,
        bom: bom,
      );
      if (saved) show('تم حفظ $fileName', ok);
    } catch (_) {
      show('تعذر التصدير، حاول مرة أخرى', bad);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _exportAll() => _export(
        sections: const ['catalog', 'users', 'grades'],
        fileName: 'registration-export-${_today()}.json',
        mimeType: 'application/json',
        bom: false,
        build: (data) => jsonEncode(data),
      );

  Future<void> _exportCsv(ExportSection section) => _export(
        sections: [section.package],
        fileName: section.fileName,
        build: (data) => section.toCsvText(data[section.id] as List? ?? const []),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Section(
          icon: Icons.file_download_outlined,
          title: 'تصدير',
          description: 'النسخة الكاملة فيها كل بيانات الجامعة: اللوائح والبرامج والمواد '
              'والخطط والمتطلبات والفصول والحسابات والدرجات، وتنفع لنقلها لنسخة تانية '
              'من النظام أو كنسخة احتياطية. ملفات CSV تتفتح في Excel.',
          children: [
            FilledButton.icon(
              key: const Key('export-all'),
              style: AppTheme.primaryAction(context),
              onPressed: _busy ? null : _exportAll,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Icon(Icons.inventory_2_outlined),
              label: const Text('نسخة كاملة (JSON)'),
            ),
            for (final section in csvExportSections)
              OutlinedButton.icon(
                key: Key('export-${section.id}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _busy ? null : () => _exportCsv(section),
                icon: const Icon(Icons.table_chart_outlined),
                label: Text(section.title),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _Section(
          icon: Icons.file_upload_outlined,
          title: 'استيراد',
          description: 'كل استيراد بيتفحص الأول من غير ما يضيف حاجة، ولو فيه صف فيه مشكلة '
              'بتشوف رقمه وسببه وولا حاجة بتتضاف. الاستيراد بالأكواد، فنفس الملف ينفع يتستورد '
              'أكتر من مرة من غير تكرار.',
          children: [
            FilledButton.icon(
              key: const Key('import-package'),
              style: AppTheme.primaryAction(context),
              onPressed: () => showImportDialog(context, packageImportJob),
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('استيراد نسخة كاملة'),
            ),
            for (final (key, spec) in [
              ('import-users', usersSpec),
              ('import-courses', coursesSpec),
              ('import-plan', planSpec),
              ('import-prerequisites', prerequisitesSpec),
              ('import-grades', gradesSpec),
            ])
              OutlinedButton.icon(
                key: Key(key),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => showImportDialog(
                  context,
                  spec == usersSpec ? usersImportJob : csvImportJob(spec),
                ),
                icon: const Icon(Icons.upload_file),
                label: Text(spec.title.replaceFirst('استيراد ', '').replaceFirst(' من ملف', '')),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('لازم تعرف', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 8),
                for (final line in const [
                  'كلمات السر مبتتصدّرش (محفوظة مشفرة ومينفعش ترجع). الحسابات الجديدة اللي بتتعمل عند '
                      'الاستيراد بتاخد كلمات سر عشوائية بتظهر مرة واحدة، واحفظ ملفها وزعه.',
                  'حسابات مسئول النظام مبتتصدّرش؛ كل نسخة من النظام ليها مسئولها.',
                  'الشعب والمواعيد وطلبات التسجيل الحالية مبتتنقلش؛ انقل البيانات بين الفصول '
                      'أو سجّل الشعب في النسخة الجديدة.',
                  'الدرجات المستوردة بتتحسب بها المعدلات والساعات المجتازة والمواد المفتوحة للطالب تلقائيًا.',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('•  ', style: muted),
                        Expanded(child: Text(line, style: muted)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.description,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(description,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: children),
          ],
        ),
      ),
    );
  }
}
