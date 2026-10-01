import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/files/file_gateway.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../data/import_file.dart';
import '../../data/manager_models.dart';
import '../../providers/manager_providers.dart';

/// نتيجة قراءة الملف: اللي هيتبعت للداتابيز وعدده، أو سبب إن الملف مش صالح.
class JobInput {
  const JobInput.ok(this.payload, this.count) : error = null;
  const JobInput.error(this.error)
      : payload = null,
        count = 0;

  final Object? payload;
  final int count;
  final String? error;

  bool get ok => error == null;
}

/// مهمة استيراد: ملف يتقرا ويتفحص في الداتابيز ثم يتطبق (حسابات، مواد، خطة، درجات، نسخة كاملة).
class ImportJob {
  const ImportJob({
    required this.title,
    required this.help,
    required this.unit,
    required this.extensions,
    required this.parse,
    required this.run,
    this.templateFile,
    this.template,
    this.credentialsFile = 'credentials.csv',
  });

  final String title;
  final String help;

  /// "حساب" / "مادة" / "درجة"... بيظهر جنب الأرقام.
  final String unit;
  final List<String> extensions;
  final String? templateFile;
  final String? template;
  final String credentialsFile;
  final JobInput Function(String text) parse;
  final Future<ImportReport> Function(WidgetRef ref, Object payload, {required bool dryRun}) run;
}

/// استيراد ملف CSV واحد من نوع [spec] (مواد، خطة، متطلبات، درجات).
ImportJob csvImportJob(ImportSpec spec) => ImportJob(
      title: spec.title,
      help: spec.help,
      unit: spec.unit,
      extensions: const ['csv', 'txt'],
      templateFile: spec.templateFile,
      template: spec.templateCsv,
      parse: (text) {
        final parsed = parseCsvWithSpec(spec, text);
        return parsed.ok
            ? JobInput.ok(parsed.rows, parsed.rows.length)
            : JobInput.error(parsed.error);
      },
      run: (ref, payload, {required dryRun}) => ref
          .read(dataActionsProvider)
          .importRows(spec.kind, payload as List<Map<String, String>>, dryRun: dryRun),
    );

/// الحسابات: الصف الموجود كوده بيتعتبر غلط (عشان مفيش تكرار بالغلط).
final usersImportJob = ImportJob(
  title: usersSpec.title,
  help: usersSpec.help,
  unit: usersSpec.unit,
  extensions: const ['csv', 'txt'],
  templateFile: usersSpec.templateFile,
  template: usersSpec.templateCsv,
  parse: (text) {
    final parsed = parseCsvWithSpec(usersSpec, text);
    return parsed.ok
        ? JobInput.ok(parsed.rows, parsed.rows.length)
        : JobInput.error(parsed.error);
  },
  run: (ref, payload, {required dryRun}) => ref
      .read(accountActionsProvider)
      .importUsers(payload as List<Map<String, String>>, dryRun: dryRun),
);

const _packageSections = [
  'regulations', 'programs', 'elective_groups', 'courses', 'plan',
  'prerequisites', 'semesters', 'users', 'grades',
];

/// النسخة الكاملة (JSON) اللي اتصدّرت من تطبيق تاني أو من نفس التطبيق.
final packageImportJob = ImportJob(
  title: 'استيراد نسخة كاملة',
  help: 'ملف JSON اتصدّر من "نسخة كاملة". بيتضاف أو يتحدّث كل شيء بالأكواد، '
      'فينفع تستورد نفس النسخة أكتر من مرة من غير تكرار. الحسابات الموجودة بتتسيب زي ما هي، '
      'والحسابات الجديدة بتاخد كلمات سر عشوائية بتظهر مرة واحدة. '
      'لو أي صف فيه مشكلة ولا حاجة بتتضاف.',
  unit: 'صف',
  extensions: const ['json'],
  credentialsFile: 'credentials.csv',
  parse: (text) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      return const JobInput.error('الملف مش JSON صالح');
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'mti-registration-export' ||
        decoded['version'] != 1) {
      return const JobInput.error('ده مش ملف نسخة كاملة من النظام');
    }
    final Map<String, dynamic> package = decoded;
    var count = 0;
    for (final section in _packageSections) {
      final rows = package[section];
      if (rows is List) count += rows.length;
    }
    return count == 0
        ? const JobInput.error('الملف لا يحتوي على أي بيانات')
        : JobInput.ok(package, count);
  },
  run: (ref, payload, {required dryRun}) => ref
      .read(dataActionsProvider)
      .importPackage(payload as Map<String, dynamic>, dryRun: dryRun),
);

const sectionLabels = {
  'regulations': 'اللوائح',
  'programs': 'البرامج',
  'elective_groups': 'المجموعات الاختيارية',
  'courses': 'المواد',
  'plan': 'مواد الخطط',
  'prerequisites': 'المتطلبات السابقة',
  'semesters': 'الفصول الدراسية',
  'users': 'الحسابات',
  'grades': 'الدرجات',
};

/// اختيار ملف ← فحص ← استيراد. الفحص والاستيراد في الداتابيز في transaction واحدة،
/// فلو فيه صف غلط ولا حاجة بتتضاف. لو اتولّدت كلمات سر بتتعرض مرة واحدة ويتحفظ ملفها.
Future<void> showImportDialog(BuildContext context, ImportJob job) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ImportDialog(job: job),
    );

class ImportDialog extends ConsumerStatefulWidget {
  const ImportDialog({super.key, required this.job});

  final ImportJob job;

  @override
  ConsumerState<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends ConsumerState<ImportDialog> {
  String? _fileName;
  JobInput? _input;
  ImportReport? _report;
  bool _busy = false;
  String? _error;
  String? _notice;

  ImportJob get _job => widget.job;
  bool get _applied => _report?.applied ?? false;

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      final file = await ref
          .read(fileGatewayProvider)
          .pickTextFile(extensions: _job.extensions);
      if (file == null) return;
      setState(() {
        _fileName = file.name;
        _input = _job.parse(file.content);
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
            fileName: _job.templateFile!,
            content: _job.template!,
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
      final report = await _job.run(ref, _input!.payload!, dryRun: dryRun);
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

  Iterable<ImportRowResult> get _withPasswords => [
        for (final r in _report?.rows ?? const <ImportRowResult>[])
          if (r.ok && r.password != null) r,
      ];

  Future<void> _saveCredentials() async {
    final rows = [
      for (final r in _withPasswords)
        (
          code: r.code.contains(' · ') ? r.code.split(' · ').last : r.code,
          name: r.name,
          password: r.password!,
        ),
    ];
    try {
      final saved = await ref.read(fileGatewayProvider).saveTextFile(
            fileName: _job.credentialsFile,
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
    final input = _input;
    final report = _report;

    return AlertDialog(
      title: Text(_job.title),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_applied) ...[
                Text(_job.help, style: muted),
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
                    if (_job.template != null)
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
                if (input != null && !input.ok)
                  Text(input.error!,
                      key: const Key('import-file-error'),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: UiStatus.rejected.color(context)))
                else if (input != null)
                  Text('${input.count} ${_job.unit}', style: muted),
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
        if (!_applied && input != null && input.ok) ...[
          if (report == null || !report.allValid)
            FilledButton(
              onPressed: _busy ? null : () => _run(dryRun: true),
              child: const Text('فحص الملف'),
            )
          else
            FilledButton(
              onPressed: _busy ? null : () => _run(dryRun: false),
              child: Text('استيراد ${report.total} ${_job.unit}'),
            ),
        ],
        if (_applied && _withPasswords.isNotEmpty)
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

    return [
      const SizedBox(height: 12),
      if (report.allValid)
        Text(
          'الملف سليم: ${report.total} ${_job.unit} جاهز للاستيراد.',
          key: const Key('import-valid'),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: UiStatus.available.color(context)),
        )
      else
        Text(
          '${report.failed} صف فيه مشاكل من ${report.total}. صحّح الملف واختاره تاني، '
          'ولا حاجة اتضافت.',
          key: const Key('import-invalid'),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: UiStatus.rejected.color(context)),
        ),
      ..._sectionsSummary(context, report),
      if (!report.allValid) ...[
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
      ],
    ];
  }

  /// أرقام كل قسم في النسخة الكاملة.
  List<Widget> _sectionsSummary(BuildContext context, ImportReport report) {
    if (report.sections.isEmpty) return const [];
    final theme = Theme.of(context);

    return [
      const SizedBox(height: 8),
      Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          for (final e in report.sections.entries)
            Text(
              '${sectionLabels[e.key] ?? e.key}: ${e.value.total}'
              '${e.value.failed > 0 ? ' (${e.value.failed} فيها مشاكل)' : ''}',
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    ];
  }

  List<Widget> _appliedResult(BuildContext context, ImportReport report) {
    final theme = Theme.of(context);
    final passwords = _withPasswords.toList();

    return [
      Text(
        'تم استيراد ${report.total} ${_job.unit}.',
        key: const Key('import-applied'),
        style: theme.textTheme.titleMedium
            ?.copyWith(color: UiStatus.available.color(context)),
      ),
      ..._sectionsSummary(context, report),
      if (passwords.isNotEmpty) ...[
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
              for (final r in passwords)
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
      ],
    ];
  }
}
