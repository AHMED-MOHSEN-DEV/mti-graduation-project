import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/files/file_gateway.dart';
import '../../../../core/files/spreadsheet.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../data/import_file.dart';
import '../../data/manager_models.dart';
import '../../providers/manager_providers.dart';
import 'sheet_mapping.dart';
import '../../../../core/l10n/l10n.dart';

/// نتيجة قراءة الملف: اللي هيتبعت للداتابيز وعدده، أو سبب إن الملف مش صالح.
class JobInput {
  const JobInput.ok(this.payload, this.count) : error = null;
  const JobInput.error(this.error) : payload = null, count = 0;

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
    required this.run,
    this.parse,
    this.spec,
    this.credentialsFile = 'credentials.csv',
    this.toggleLabel,
    this.toggleFixes = const {},
    this.context,
  });

  final String title;
  final String help;

  /// "حساب" / "مادة" / "درجة"... بيظهر جنب الأرقام.
  final String unit;
  final List<String> extensions;
  final String credentialsFile;

  /// ملف جدول (Excel / CSV) من النوع ده: الشاشة بتختار الورقة وبتطابق الأعمدة، ونموذجه بيتحمل كـ Excel.
  final ImportSpec? spec;

  /// لغير الجداول (النسخة الكاملة JSON).
  final JobInput Function(String text)? parse;

  /// اختيار إضافي (Checkbox) بيتبعت لـ [run] كـ `toggle`، زي "تخطي المواد المجهولة".
  final String? toggleLabel;

  /// أكواد الأخطاء اللي الاختيار ده بيحلها (زي `course_not_found`): لو كل الأخطاء منها
  /// بيظهر زرار يفعّله ويفحص تاني، عشان الاختيار ممكن يبقى متشاف فوق.
  final Set<String> toggleFixes;

  /// سطر بيوضح الاستيراد رايح فين (زي الفصل المختار).
  final String? context;

  final Future<ImportReport> Function(
    WidgetRef ref,
    Object payload, {
    required bool dryRun,
    bool toggle,
  })
  run;
}

/// استيراد ورقة Excel أو ملف CSV من نوع [spec] (مواد، خطة، متطلبات، درجات).
ImportJob csvImportJob(ImportSpec spec) => ImportJob(
  title: spec.title,
  help: spec.help,
  unit: spec.unit,
  extensions: spreadsheetExtensions,
  spec: spec,
  run: (ref, payload, {required dryRun, toggle = false}) => ref
      .read(dataActionsProvider)
      .importRows(
        spec.kind,
        payload as List<Map<String, String>>,
        dryRun: dryRun,
      ),
);

/// الحسابات: الصف الموجود كوده بيتعتبر غلط (عشان مفيش تكرار بالغلط).
ImportJob get usersImportJob => ImportJob(
  title: usersSpec.title,
  help: usersSpec.help,
  unit: usersSpec.unit,
  extensions: spreadsheetExtensions,
  spec: usersSpec,
  run: (ref, payload, {required dryRun, toggle = false}) => ref
      .read(accountActionsProvider)
      .importUsers(payload as List<Map<String, String>>, dryRun: dryRun),
);

const _packageSections = [
  'regulations',
  'programs',
  'elective_groups',
  'courses',
  'plan',
  'prerequisites',
  'semesters',
  'users',
  'grades',
];

/// النسخة الكاملة (JSON) اللي اتصدّرت من تطبيق تاني أو من نفس التطبيق.
ImportJob get packageImportJob => ImportJob(
  title: tr.importAFullCopy,
  help: tr.aJsonFileExportedFrom,
  unit: tr.row,
  extensions: const ['json'],
  credentialsFile: 'credentials.csv',
  parse: (text) {
    Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      return JobInput.error(tr.theFileIsNotValid);
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'mti-registration-export' ||
        decoded['version'] != 1) {
      return JobInput.error(tr.thisIsNotAFull);
    }
    final Map<String, dynamic> package = decoded;
    var count = 0;
    for (final section in _packageSections) {
      final rows = package[section];
      if (rows is List) count += rows.length;
    }
    return count == 0
        ? JobInput.error(tr.theFileContainsNoData)
        : JobInput.ok(package, count);
  },
  run: (ref, payload, {required dryRun, toggle = false}) => ref
      .read(dataActionsProvider)
      .importPackage(payload as Map<String, dynamic>, dryRun: dryRun),
);

Map<String, String> get sectionLabels => {
  'regulations': tr.regulations,
  'programs': tr.programs,
  'elective_groups': tr.electiveGroups,
  'courses': tr.courses,
  'plan': tr.planCourses,
  'prerequisites': tr.prerequisites2,
  'semesters': tr.academicSemesters,
  'users': tr.accounts,
  'grades': tr.grades,
  'new_sections': tr.importNewSections,
  'updated_sections': tr.importUpdatedSections,
  'meetings': tr.importMeetings,
  'skipped_rows': tr.importSkippedRows,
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
  SheetSelection? _sheets;
  ImportReport? _report;
  bool _busy = false;
  String? _error;
  String? _notice;
  bool _toggle = false;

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
        _report = null;
        _notice = null;
        _sheets = null;
        final spec = _job.spec;
        if (spec == null) {
          _input = _job.parse!(file.content);
          return;
        }
        try {
          _sheets = SheetSelection(spec, readSheets(file));
          _input = _tableInput();
        } on SpreadsheetException catch (e) {
          _input = JobInput.error(e.message);
        }
      });
    } catch (_) {
      setState(() => _error = context.l10n.couldntOpenTheFile);
    }
  }

  JobInput _tableInput() {
    final parsed = _sheets!.parsed;
    return parsed.ok
        ? JobInput.ok(parsed.rows, parsed.rows.length)
        : JobInput.error(parsed.error);
  }

  /// تغيير الورقة أو عمود: الصفوف بتتقرا من جديد ونتيجة الفحص القديمة بتتلغي.
  void _sheetsChanged() => setState(() {
    _input = _tableInput();
    _report = null;
    _notice = null;
  });

  Future<void> _downloadTemplate() async {
    final spec = _job.spec!;
    try {
      final saved = await ref
          .read(fileGatewayProvider)
          .saveBinaryFile(
            fileName: spec.excelTemplateFile,
            bytes: spec.templateXlsx,
            mimeType: xlsxMimeType,
          );
      if (saved && mounted) {
        setState(() => _notice = context.l10n.theTemplateWasSaved);
      }
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldntSaveTheFile);
    }
  }

  Future<void> _run({required bool dryRun}) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final report = await _job.run(
        ref,
        _input!.payload!,
        dryRun: dryRun,
        toggle: _toggle,
      );
      if (!mounted) return;
      if (report.result != 'ok') {
        setState(() => _error = rejectionMessage(report.result));
      } else {
        setState(() => _report = report);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.couldntReachTheServerPlease);
      }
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
      final saved = await ref
          .read(fileGatewayProvider)
          .saveTextFile(
            fileName: _job.credentialsFile,
            content: credentialsCsv(rows),
          );
      if (saved && mounted) {
        setState(() => _notice = context.l10n.theSignInDetailsWere);
      }
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldntSaveTheFile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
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
                if (_job.context != null) ...[
                  const SizedBox(height: 4),
                  Text(_job.context!, style: theme.textTheme.titleSmall),
                ],
                if (_job.toggleLabel != null)
                  CheckboxListTile(
                    key: const Key('import-toggle'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _toggle,
                    title: Text(_job.toggleLabel!),
                    onChanged: _busy
                        ? null
                        : (v) => setState(() {
                            _toggle = v ?? false;
                            _report = null;
                          }),
                  ),
                if (_job.spec != null) ...[
                  const SizedBox(height: 4),
                  Text(context.l10n.importFormatsHint, style: muted),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _busy ? null : _pick,
                      icon: const Icon(Icons.upload_file),
                      label: Text(
                        _fileName == null
                            ? context.l10n.chooseAFile
                            : context.l10n.changeTheFile,
                      ),
                    ),
                    if (_job.spec != null)
                      OutlinedButton.icon(
                        key: const Key('import-template'),
                        onPressed: _busy ? null : _downloadTemplate,
                        icon: const Icon(Icons.download),
                        label: Text(context.l10n.downloadExcelTemplate),
                      ),
                  ],
                ),
              ],
              if (_fileName != null && !_applied) ...[
                const SizedBox(height: 12),
                Text(
                  _fileName!,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.titleSmall,
                ),
                if (_sheets != null)
                  SheetOptions(
                    selection: _sheets!,
                    onChanged: _sheetsChanged,
                    enabled: !_busy,
                  ),
                if (input != null && !input.ok)
                  Text(
                    input.error!,
                    key: const Key('import-file-error'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: UiStatus.rejected.color(context),
                    ),
                  )
                else if (input != null)
                  Text('${input.count} ${_job.unit}', style: muted),
              ],
              if (report != null && !report.applied)
                ..._checkResult(context, report),
              if (report != null && report.applied)
                ..._appliedResult(context, report),
              if (_notice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _notice!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: UiStatus.available.color(context),
                    ),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    key: const Key('import-error'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: UiStatus.rejected.color(context),
                    ),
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
          child: Text(_applied ? context.l10n.close : context.l10n.cancel),
        ),
        if (!_applied && input != null && input.ok) ...[
          if (report == null || !report.allValid)
            FilledButton(
              onPressed: _busy ? null : () => _run(dryRun: true),
              child: Text(context.l10n.checkTheFile),
            )
          else
            FilledButton(
              onPressed: _busy ? null : () => _run(dryRun: false),
              child: Text(context.l10n.import3(report.total, _job.unit)),
            ),
        ],
        if (_applied && _withPasswords.isNotEmpty)
          FilledButton.icon(
            onPressed: _saveCredentials,
            icon: const Icon(Icons.save_alt),
            label: Text(context.l10n.saveSignInDetails),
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
          context.l10n.theFileIsValidReady(report.total, _job.unit),
          key: const Key('import-valid'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: UiStatus.available.color(context),
          ),
        )
      else
        Text(
          context.l10n.ofRowsHaveProblemsFix(report.failed, report.total),
          key: const Key('import-invalid'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: UiStatus.rejected.color(context),
          ),
        ),
      if (_canFixByToggle(report)) ...[
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          key: const Key('import-fix-toggle'),
          onPressed: _busy
              ? null
              : () {
                  setState(() => _toggle = true);
                  _run(dryRun: true);
                },
          icon: const Icon(Icons.skip_next),
          label: Text(context.l10n.importSkipRowsAndCheck(report.failed)),
        ),
      ],
      // الأرقام كلها صفر لو الفحص وقف قبل التطبيق (زي الجدول)، فمبنعرضهاش
      if (report.allValid || report.sections.values.any((c) => c.total > 0))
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
      ..._notes(context, report),
    ];
  }

  bool _canFixByToggle(ImportReport report) =>
      !report.allValid &&
      !_toggle &&
      _job.toggleFixes.isNotEmpty &&
      report.errors.isNotEmpty &&
      report.errors.every((r) => _job.toggleFixes.contains(r.result));

  /// ملاحظات مش بتمنع الاستيراد (لونها كهرماني).
  List<Widget> _notes(BuildContext context, ImportReport report) {
    if (report.notes.isEmpty) return const [];
    final theme = Theme.of(context);
    final color = UiStatus.pending.color(context);

    return [
      const SizedBox(height: 8),
      Text(
        context.l10n.importNotesTitle,
        key: const Key('import-notes'),
        style: theme.textTheme.bodyMedium?.copyWith(color: color),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 160),
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final r in report.notes)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Text('${r.row}', style: theme.textTheme.labelLarge),
                title: Text(
                  rejectionMessage(r.result),
                  style: TextStyle(color: color),
                ),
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
              '${e.value.failed > 0 ? context.l10n.sectionProblemsSuffix(e.value.failed) : ''}',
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
        context.l10n.imported(report.total, _job.unit),
        key: const Key('import-applied'),
        style: theme.textTheme.titleMedium?.copyWith(
          color: UiStatus.available.color(context),
        ),
      ),
      ..._sectionsSummary(context, report),
      ..._notes(context, report),
      if (passwords.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(
          context.l10n.passwordsAreShownHereOnly,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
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
