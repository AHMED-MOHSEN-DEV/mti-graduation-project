import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/files/file_gateway.dart';
import '../../../../core/files/spreadsheet.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/import_file.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';
import 'sheet_mapping.dart';
import '../../../../core/l10n/l10n.dart';

/// معالج لائحة جديدة: اللائحة وحدودها + البرنامج + ورقة الخطة (Excel أو CSV) في خطوة واحدة.
/// بيفحص الورقة الأول (من غير ما يضيف حاجة)، وبعدين ينشئ كل حاجة مرة واحدة.
/// اللائحة بتتعمل مسودة، ومسئول النظام ينشرها لما يبقى جاهز.
/// بيرجّع true لو اتعملت اللائحة.
Future<bool> showNewRegulationWizard(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const NewRegulationWizard(),
    ) ??
    false;

class NewRegulationWizard extends ConsumerStatefulWidget {
  const NewRegulationWizard({super.key});

  @override
  ConsumerState<NewRegulationWizard> createState() => _NewRegulationWizardState();
}

class _NewRegulationWizardState extends ConsumerState<NewRegulationWizard> {
  final _formKey = GlobalKey<FormState>();
  final _regCode = TextEditingController();
  final _regNameAr = TextEditingController();
  final _regNameEn = TextEditingController();
  final _year = TextEditingController();
  final _default = TextEditingController(text: '18');
  final _high = TextEditingController(text: '21');
  final _threshold = TextEditingController(text: '3.00');
  final _summer = TextEditingController(text: '9');
  final _low = TextEditingController();
  final _lowThreshold = TextEditingController(text: '2.00');
  final _summerLow = TextEditingController();
  final _progCode = TextEditingController();
  final _progNameAr = TextEditingController();
  final _progNameEn = TextEditingController();
  final _credits = TextEditingController();

  String? _fileName;
  SheetSelection? _sheets;
  List<Map<String, String>> _rows = const [];
  String? _fileError;
  ImportReport? _report;
  bool _busy = false;
  String? _error;
  String? _notice;

  List<TextEditingController> get _controllers => [
        _regCode, _regNameAr, _regNameEn, _year, _default, _high, _threshold,
        _summer, _low, _lowThreshold, _summerLow, _progCode, _progNameAr,
        _progNameEn, _credits,
      ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  double _number(TextEditingController c) =>
      double.parse(c.text.trim().replaceAll(',', '.'));

  Map<String, dynamic> get _regulation => {
        'code': _regCode.text.trim(),
        'name_ar': _regNameAr.text.trim(),
        'name_en': _regNameEn.text.trim(),
        'effective_year': IntField.parse(_year),
        'max_credits_default': IntField.parse(_default),
        'max_credits_high': IntField.parse(_high),
        'high_gpa_threshold': _number(_threshold),
        'max_credits_summer': IntField.parse(_summer),
        'max_credits_low': IntField.parse(_low),
        'low_gpa_threshold': _number(_lowThreshold),
        'max_credits_summer_low': IntField.parse(_summerLow),
      };

  Map<String, dynamic> get _program => {
        'code': _progCode.text.trim(),
        'name_ar': _progNameAr.text.trim(),
        'name_en': _progNameEn.text.trim(),
        'total_credits': IntField.parse(_credits),
      };

  /// أي تعديل بعد الفحص بيلغي نتيجته.
  void _changed() {
    if (_report != null || _notice != null) {
      setState(() {
        _report = null;
        _notice = null;
      });
    }
  }

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      final file = await ref
          .read(fileGatewayProvider)
          .pickTextFile(extensions: spreadsheetExtensions);
      if (file == null) return;
      setState(() {
        _fileName = file.name;
        try {
          _sheets = SheetSelection(planSheetSpec, readSheets(file));
          _readRows();
        } on SpreadsheetException catch (e) {
          _sheets = null;
          _rows = const [];
          _fileError = e.message;
        }
        _report = null;
        _notice = null;
      });
    } catch (_) {
      setState(() => _error = context.l10n.couldntOpenTheFile);
    }
  }

  void _readRows() {
    final parsed = _sheets!.parsed;
    _rows = parsed.rows;
    _fileError = parsed.error;
  }

  void _sheetsChanged() => setState(() {
        _readRows();
        _report = null;
        _notice = null;
      });

  Future<void> _downloadTemplate() async {
    try {
      final saved = await ref.read(fileGatewayProvider).saveBinaryFile(
            fileName: planSheetSpec.excelTemplateFile,
            bytes: planSheetSpec.templateXlsx,
            mimeType: xlsxMimeType,
          );
      if (saved && mounted) setState(() => _notice = context.l10n.theTemplateWasSaved);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldntSaveTheFile);
    }
  }

  Future<void> _run({required bool dryRun}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_rows.isEmpty) {
      setState(() => _error = context.l10n.chooseThePlanSheetFile);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final report = await ref.read(catalogActionsProvider).createRegulationPackage(
            regulation: _regulation,
            program: _program,
            rows: _rows,
            dryRun: dryRun,
          );
      if (!mounted) return;
      if (report.result != 'ok') {
        setState(() => _error = rejectionMessage(report.result));
      } else if (report.applied) {
        Navigator.of(context).pop(true);
        return;
      } else {
        setState(() => _report = report);
      }
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldntReachTheServerPlease);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final report = _report;

    return AlertDialog(
      title: Text(context.l10n.newRegulationWithAPlan),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          onChanged: _changed,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.addARegulationItsProgram,
                  style: muted,
                ),
                const SizedBox(height: 16),
                Text(context.l10n.regulation, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                _text(_regCode, context.l10n.regulationCode, key: 'wiz-reg-code', ltr: true, helper: context.l10n.exampleR2022),
                _text(_regNameAr, context.l10n.regulationName, key: 'wiz-reg-name'),
                _text(_regNameEn, context.l10n.englishNameOptional, ltr: true, required: false),
                IntField(controller: _year, label: context.l10n.yearOfEffectOptional, required: false),
                const SizedBox(height: 4),
                ExpansionTile(
                  maintainState: true,
                  tilePadding: EdgeInsets.zero,
                  title: Text(context.l10n.creditLimitsPerTerm, style: theme.textTheme.titleSmall),
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  children: [
                    IntField(controller: _default, label: context.l10n.normalMaximum),
                    const SizedBox(height: 12),
                    IntField(controller: _high, label: context.l10n.maximumForHighGpaStudents),
                    const SizedBox(height: 12),
                    _decimal(_threshold, context.l10n.gpaRequiredForTheHigher),
                    const SizedBox(height: 12),
                    IntField(controller: _summer, label: context.l10n.maximumInTheSummerSemester),
                    const SizedBox(height: 12),
                    IntField(
                        controller: _low,
                        label: context.l10n.maximumForLowGpaOptional,
                        required: false),
                    const SizedBox(height: 12),
                    _decimal(_lowThreshold, context.l10n.gpaBelowWhichCountsAs),
                    const SizedBox(height: 12),
                    IntField(
                        controller: _summerLow,
                        label: context.l10n.summerMaximumForAGpa,
                        required: false),
                  ],
                ),
                const SizedBox(height: 8),
                Text(context.l10n.program, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                _text(_progCode, context.l10n.programCode, key: 'wiz-prog-code', ltr: true, helper: context.l10n.exampleComm22),
                _text(_progNameAr, context.l10n.programName, key: 'wiz-prog-name-ar'),
                _text(_progNameEn, context.l10n.englishName, key: 'wiz-prog-name-en', ltr: true),
                IntField(
                  key: const Key('wiz-credits'),
                  controller: _credits,
                  label: context.l10n.totalGraduationCredits,
                  helper: context.l10n.mustEqualTheTotalCredits,
                ),
                const SizedBox(height: 16),
                Text(context.l10n.planSheet, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Text(planSheetSpec.help, style: muted),
                const SizedBox(height: 4),
                Text(context.l10n.importFormatsHint, style: muted),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      key: const Key('wiz-pick'),
                      onPressed: _busy ? null : _pick,
                      icon: const Icon(Icons.upload_file),
                      label: Text(_fileName == null ? context.l10n.chooseAFile : context.l10n.changeTheFile),
                    ),
                    OutlinedButton.icon(
                      key: const Key('wiz-template'),
                      onPressed: _busy ? null : _downloadTemplate,
                      icon: const Icon(Icons.download),
                      label: Text(context.l10n.downloadExcelTemplate),
                    ),
                  ],
                ),
                if (_fileName != null) ...[
                  const SizedBox(height: 8),
                  Text(_fileName!,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.titleSmall),
                  if (_sheets != null)
                    SheetOptions(
                      selection: _sheets!,
                      onChanged: _sheetsChanged,
                      enabled: !_busy,
                    ),
                  if (_fileError != null)
                    Text(_fileError!,
                        key: const Key('wiz-file-error'),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: UiStatus.rejected.color(context)))
                  else
                    Text('${_rows.length} ${planSheetSpec.unit}', style: muted),
                ],
                if (report != null) ..._checkResult(context, report),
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
                    child: Text(_error!,
                        key: const Key('wiz-error'),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: UiStatus.rejected.color(context))),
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
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        if (report != null && report.allValid)
          FilledButton(
            key: const Key('wiz-create'),
            onPressed: _busy ? null : () => _run(dryRun: false),
            child: Text(context.l10n.createTheRegulation),
          )
        else
          FilledButton(
            key: const Key('wiz-check'),
            onPressed: _busy || _fileError != null ? null : () => _run(dryRun: true),
            child: Text(context.l10n.check),
          ),
      ],
    );
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    String? key,
    bool ltr = false,
    bool required = true,
    String? helper,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: key == null ? null : Key(key),
          controller: controller,
          textDirection: ltr ? TextDirection.ltr : null,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: label, helperText: helper),
          validator: required
              ? (v) => v == null || v.trim().isEmpty ? context.l10n.required : null
              : null,
        ),
      );

  Widget _decimal(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textDirection: TextDirection.ltr,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: label, helperText: context.l10n.from0To4),
        validator: (v) {
          final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
          return n == null || n < 0 || n > 4 ? context.l10n.aNumberFrom0To : null;
        },
      );

  List<Widget> _checkResult(BuildContext context, ImportReport report) {
    final theme = Theme.of(context);

    return [
      const SizedBox(height: 12),
      if (report.allValid)
        Text(
          context.l10n.thePlanIsValidTotal(report.total, planSheetSpec.unit, report.planCredits ?? 0, report.programCredits ?? 0),
          key: const Key('wiz-valid'),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: UiStatus.available.color(context)),
        )
      else ...[
        Text(
          context.l10n.problemsFixTheDataOr(report.failed),
          key: const Key('wiz-invalid'),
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
                  leading: Text(r.row == 0 ? '—' : '${r.row}',
                      style: theme.textTheme.labelLarge),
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
}
