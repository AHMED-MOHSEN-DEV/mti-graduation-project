import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/files/file_gateway.dart';
import '../../../../core/files/spreadsheet.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../data/import_file.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';
import '../../data/plan_sheet_review.dart';
import 'sheet_mapping.dart';
import '../../../../core/l10n/l10n.dart';

/// معالج لائحة جديدة، خطوة ورا خطوة:
///   1) ورقة الخطة (Excel أو CSV)  2) اللائحة  3) حدود الساعات  4) البرنامج  5) المراجعة والإنشاء
/// كل خطوة بتتراجع قبل اللي بعدها. في الآخر بيفحص الورقة (من غير ما يضيف حاجة)،
/// وبعدين ينشئ كل حاجة مرة واحدة. اللائحة بتتعمل مسودة، ومسئول النظام ينشرها لما يبقى جاهز.
///
/// مع [regulation]: برنامج جديد بخطته تحت لائحة موجودة (اللائحة بتضم أكتر من برنامج، وكل
/// ورقة خطة لبرنامج واحد): الورقة ← البرنامج ← المراجعة، من غير خطوات اللائحة وحدودها.
/// بيرجّع true لو اتعملت اللائحة (أو البرنامج).
Future<bool> showNewRegulationWizard(
  BuildContext context, {
  Regulation? regulation,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => NewRegulationWizard(regulation: regulation),
    ) ??
    false;

/// برنامج جديد بخطته تحت [regulation]، بنفس طريقة المعالج: الورقة الأول ثم البيانات.
Future<bool> showAddProgramWizard(
  BuildContext context,
  Regulation regulation,
) => showNewRegulationWizard(context, regulation: regulation);

enum _Step { sheet, regulation, limits, program, review }

class NewRegulationWizard extends ConsumerStatefulWidget {
  const NewRegulationWizard({super.key, this.regulation});

  /// لو موجودة: البرنامج بيتضاف تحتها بدل ما تتعمل لائحة جديدة.
  final Regulation? regulation;

  @override
  ConsumerState<NewRegulationWizard> createState() =>
      _NewRegulationWizardState();
}

class _NewRegulationWizardState extends ConsumerState<NewRegulationWizard> {
  final _formKeys = {for (final s in _Step.values) s: GlobalKey<FormState>()};
  final _regCode = TextEditingController();
  final _regNameAr = TextEditingController();
  final _regNameEn = TextEditingController();
  final _year = TextEditingController();
  final _courseCount = TextEditingController();
  String _system = studySystems.first;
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

  /// برنامج تحت لائحة موجودة؟
  bool get _addingProgram => widget.regulation != null;

  /// خطوات الوضع الحالي بالترتيب.
  List<_Step> get _steps => _addingProgram
      ? const [_Step.sheet, _Step.program, _Step.review]
      : _Step.values;

  int _indexOf(_Step s) => _steps.indexOf(s);

  _Step _step = _Step.sheet;

  /// أبعد خطوة وصلها (الخطوات اللي قبلها بتتفتح من الشريط فوق).
  _Step _reached = _Step.sheet;

  String? _fileName;
  SheetSelection? _sheets;
  List<Map<String, String>> _rows = const [];

  /// مراجعة الورقة على الجهاز أول ما تترفع (أخطاء، لبس، وأرقام بتتملى في باقي الخطوات).
  PlanSheetReview? _review;

  /// الحقول اللي اتملت من الورقة (بتتحدث لو الورقة اتغيرت، طول ما المسئول معدّلهاش).
  final Map<TextEditingController, String> _autoFilled = {};
  String? _fileError;
  ImportReport? _report;
  bool _busy = false;
  String? _error;
  String? _notice;

  List<TextEditingController> get _controllers => [
    _regCode,
    _regNameAr,
    _regNameEn,
    _year,
    _courseCount,
    _default,
    _high,
    _threshold,
    _summer,
    _low,
    _lowThreshold,
    _summerLow,
    _progCode,
    _progNameAr,
    _progNameEn,
    _credits,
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
    'study_system': _system,
    'course_count': IntField.parse(_courseCount),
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

  // ---------- التنقل بين الخطوات ----------

  /// الخطوة الحالية سليمة؟ (الحقول، أو الملف في خطوة الورقة)
  bool _validateCurrent() {
    if (_step == _Step.sheet) {
      if (_rows.isEmpty ||
          _fileError != null ||
          (_review?.hasErrors ?? false)) {
        setState(
          () => _error =
              _fileError ??
              (_rows.isEmpty
                  ? context.l10n.chooseThePlanSheetFile
                  : context.l10n.sheetReviewErrors(_review!.errors.length)),
        );
        return false;
      }
      return true;
    }
    return _formKeys[_step]!.currentState?.validate() ?? true;
  }

  void _goTo(_Step target) {
    if (_indexOf(target) > _indexOf(_step) && !_validateCurrent()) return;
    setState(() {
      _error = null;
      _step = target;
      if (_indexOf(target) > _indexOf(_reached)) _reached = target;
    });
  }

  void _next() => _goTo(_steps[_indexOf(_step) + 1]);
  void _back() => _goTo(_steps[_indexOf(_step) - 1]);

  // ---------- الملف ----------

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
    _review = _fileError == null && _rows.isNotEmpty
        ? reviewPlanSheet(_rows, fileName: _fileName)
        : null;
    _prefill();
  }

  /// بيملى من الورقة الحقول الفاضية (أو اللي اتملت قبل كده من ورقة تانية ومتعدلتش).
  void _prefill() {
    final r = _review;
    if (r == null) return;
    void fill(TextEditingController c, String? value) {
      if (value == null) return;
      final current = c.text.trim();
      if (current.isEmpty || current == _autoFilled[c]) {
        c.text = value;
        _autoFilled[c] = value;
      }
    }

    fill(_courseCount, '${r.courses}');
    fill(_credits, '${r.planCredits}');
    if (r.guessedYear != null) {
      fill(_year, '${r.guessedYear}');
      fill(_regCode, 'R${r.guessedYear}');
    }
  }

  bool _isAuto(TextEditingController c) =>
      _autoFilled[c] != null && c.text.trim() == _autoFilled[c];

  void _sheetsChanged() => setState(() {
    _readRows();
    _report = null;
    _notice = null;
  });

  Future<void> _downloadTemplate() async {
    try {
      final saved = await ref
          .read(fileGatewayProvider)
          .saveBinaryFile(
            fileName: planSheetSpec.excelTemplateFile,
            bytes: planSheetSpec.templateXlsx,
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
      final actions = ref.read(catalogActionsProvider);
      final existing = widget.regulation;
      final report = existing != null
          ? await actions.addProgramPackage(
              regulationId: existing.id,
              program: _program,
              rows: _rows,
              dryRun: dryRun,
            )
          : await actions.createRegulationPackage(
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
      if (mounted) {
        setState(() => _error = context.l10n.couldntReachTheServerPlease);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  // ---------- الواجهة ----------

  String _title(_Step s) => switch (s) {
    _Step.regulation => context.l10n.regulation,
    _Step.limits => context.l10n.creditLimitsPerTerm,
    _Step.program => context.l10n.program,
    _Step.sheet => context.l10n.planSheet,
    _Step.review => context.l10n.wizStepReview,
  };

  String _hint(_Step s) => switch (s) {
    _Step.regulation => context.l10n.wizRegulationHint,
    _Step.limits => context.l10n.wizLimitsHint,
    _Step.program =>
      _addingProgram
          ? context.l10n.wizProgramUnderHint(widget.regulation!.displayName)
          : context.l10n.wizProgramHint,
    _Step.sheet =>
      _addingProgram
          ? context.l10n.wizProgramSheetHint
          : context.l10n.wizSheetFirstHint,
    _Step.review => context.l10n.wizReviewHint,
  };

  IconData _icon(_Step s) => switch (s) {
    _Step.regulation => Icons.gavel_outlined,
    _Step.limits => Icons.speed_outlined,
    _Step.program => Icons.school_outlined,
    _Step.sheet => Icons.table_chart_outlined,
    _Step.review => Icons.fact_check_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final mobile = context.isMobile;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context),
        _StepsBar(
          steps: [for (final s in _steps) (_title(s), _icon(s))],
          current: _indexOf(_step),
          reached: _indexOf(_reached),
          onTap: _busy ? null : (i) => _goTo(_steps[i]),
        ),
        const Divider(),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: mobile ? 16 : 32,
              vertical: 20,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey(_step),
                child: _stepBody(context),
              ),
            ),
          ),
        ),
        const Divider(),
        _footer(context),
      ],
    );

    if (mobile) return Dialog.fullscreen(child: body);
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980, maxHeight: 760),
        child: body,
      ),
    );
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _addingProgram
                      ? context.l10n.newProgramWithAPlan
                      : context.l10n.newRegulationWithAPlan,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  [
                    if (_addingProgram)
                      context.l10n.wizUnderRegulation(
                        widget.regulation!.displayName,
                      ),
                    context.l10n.wizStepOf(_indexOf(_step) + 1, _steps.length),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.cancel,
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final report = _report;
    final last = _step == _Step.review;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          if (_step != _steps.first)
            OutlinedButton.icon(
              key: const Key('wiz-back'),
              onPressed: _busy ? null : _back,
              icon: const Icon(Icons.arrow_back),
              label: Text(context.l10n.wizBack),
            ),
          const Spacer(),
          if (!last)
            FilledButton.icon(
              key: const Key('wiz-next'),
              onPressed: _busy ? null : _next,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: Text(context.l10n.wizNext),
            )
          else if (report != null && report.allValid)
            FilledButton.icon(
              key: const Key('wiz-create'),
              style: AppTheme.primaryAction(context),
              onPressed: _busy ? null : () => _run(dryRun: false),
              icon: const Icon(Icons.check),
              label: Text(
                _addingProgram
                    ? context.l10n.createTheProgram
                    : context.l10n.createTheRegulation,
              ),
            )
          else
            FilledButton.icon(
              key: const Key('wiz-check'),
              onPressed: _busy || _fileError != null
                  ? null
                  : () => _run(dryRun: true),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(context.l10n.check),
            ),
        ],
      ),
    );
  }

  Widget _stepBody(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final intro = [
      Row(
        children: [
          Icon(_icon(_step), color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Text(_title(_step), style: theme.textTheme.titleMedium),
        ],
      ),
      const SizedBox(height: 6),
      Text(_hint(_step), style: muted),
      const SizedBox(height: 20),
    ];

    final content = switch (_step) {
      _Step.regulation => _form(_Step.regulation, [
        _text(
          _regCode,
          context.l10n.regulationCode,
          key: 'wiz-reg-code',
          ltr: true,
          helper: _isAuto(_regCode)
              ? context.l10n.wizFilledFromSheet
              : context.l10n.exampleR2022,
        ),
        _text(_regNameAr, context.l10n.regulationName, key: 'wiz-reg-name'),
        _text(
          _regNameEn,
          context.l10n.englishNameOptional,
          ltr: true,
          required: false,
        ),
        DropdownButtonFormField<String>(
          key: const Key('wiz-reg-system'),
          initialValue: _system,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.studySystem),
          onChanged: (v) {
            setState(() => _system = v ?? _system);
            _changed();
          },
          items: [
            for (final s in studySystems)
              DropdownMenuItem(value: s, child: Text(studySystemLabel(s))),
          ],
        ),
        IntField(
          key: const Key('wiz-course-count'),
          controller: _courseCount,
          label: context.l10n.regulationCourseCount,
          helper: _isAuto(_courseCount)
              ? context.l10n.wizFilledFromSheet
              : context.l10n.regulationCourseCountHelp,
        ),
        IntField(
          controller: _year,
          label: context.l10n.yearOfEffectOptional,
          required: false,
        ),
      ]),
      _Step.limits => _form(_Step.limits, [
        IntField(controller: _default, label: context.l10n.normalMaximum),
        IntField(
          controller: _high,
          label: context.l10n.maximumForHighGpaStudents,
        ),
        _decimal(_threshold, context.l10n.gpaRequiredForTheHigher),
        IntField(
          controller: _summer,
          label: context.l10n.maximumInTheSummerSemester,
        ),
        IntField(
          controller: _low,
          label: context.l10n.maximumForLowGpaOptional,
          required: false,
        ),
        _decimal(_lowThreshold, context.l10n.gpaBelowWhichCountsAs),
        IntField(
          controller: _summerLow,
          label: context.l10n.summerMaximumForAGpa,
          required: false,
        ),
      ]),
      _Step.program => _form(_Step.program, [
        _text(
          _progCode,
          context.l10n.programCode,
          key: 'wiz-prog-code',
          ltr: true,
          helper: context.l10n.exampleComm22,
        ),
        _text(_progNameAr, context.l10n.programName, key: 'wiz-prog-name-ar'),
        _text(
          _progNameEn,
          context.l10n.englishName,
          key: 'wiz-prog-name-en',
          ltr: true,
        ),
        IntField(
          key: const Key('wiz-credits'),
          controller: _credits,
          label: context.l10n.totalGraduationCredits,
          helper: _isAuto(_credits)
              ? context.l10n.wizFilledFromSheet
              : context.l10n.mustEqualTheTotalCredits,
        ),
      ]),
      _Step.sheet => _sheetStep(context),
      _Step.review => _reviewStep(context),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...intro,
        content,
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _Banner(status: UiStatus.available, text: _notice!),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: _Banner(
              key: const Key('wiz-error'),
              status: UiStatus.rejected,
              text: _error!,
            ),
          ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  Widget _form(_Step step, List<Widget> fields) => Form(
    key: _formKeys[step],
    onChanged: _changed,
    child: _FieldGrid(children: fields),
  );

  Widget _sheetStep(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final hasFile = _fileName != null && _fileError == null && _rows.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // مكان الملف: كبير وواضح، مش زرار صغير وسط الحقول
        Material(
          color: hasFile
              ? UiStatus.available.background(context)
              : context.brand.paperSunken.withValues(alpha: 0.6),
          shape: Brand.shape(
            size: Brand.cutLarge,
            side: BorderSide(
              color: hasFile
                  ? UiStatus.available.color(context)
                  : scheme.outlineVariant,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _busy ? null : _pick,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                children: [
                  Icon(
                    hasFile ? Icons.task_outlined : Icons.upload_file,
                    size: 40,
                    color: hasFile
                        ? UiStatus.available.color(context)
                        : scheme.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _fileName ?? context.l10n.wizNoFile,
                    textDirection: _fileName == null ? null : TextDirection.ltr,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.importFormatsHint,
                    style: muted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.tonalIcon(
                        key: const Key('wiz-pick'),
                        onPressed: _busy ? null : _pick,
                        icon: const Icon(Icons.upload_file),
                        label: Text(
                          _fileName == null
                              ? context.l10n.chooseAFile
                              : context.l10n.changeTheFile,
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const Key('wiz-template'),
                        onPressed: _busy ? null : _downloadTemplate,
                        icon: const Icon(Icons.download),
                        label: Text(context.l10n.downloadExcelTemplate),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_fileName != null) ...[
          const SizedBox(height: 12),
          if (_sheets != null)
            SheetOptions(
              selection: _sheets!,
              onChanged: _sheetsChanged,
              enabled: !_busy,
            ),
          if (_fileError != null)
            _Banner(
              key: const Key('wiz-file-error'),
              status: UiStatus.rejected,
              text: _fileError!,
            )
          else if (_review != null)
            _SheetReviewPanel(review: _review!)
          else
            Text(
              '${_rows.length} ${planSheetSpec.unit}',
              style: theme.textTheme.titleSmall,
            ),
          const SizedBox(height: 8),
          Text(planSheetSpec.help, style: muted),
        ],
      ],
    );
  }

  Widget _reviewStep(BuildContext context) {
    final report = _report;
    String or(String v) => v.trim().isEmpty ? '—' : v.trim();

    final existing = widget.regulation;
    final cards = [
      if (existing != null)
        // اللائحة موجودة: بتتعرض للتأكيد بس، من غير تعديل من هنا
        _ReviewCard(
          title: context.l10n.regulation,
          icon: _icon(_Step.regulation),
          onEdit: null,
          editable: false,
          lines: [
            (context.l10n.regulationCode, existing.code),
            (context.l10n.regulationName, existing.displayName),
            (context.l10n.studySystem, studySystemLabel(existing.studySystem)),
            (context.l10n.creditLimitsPerTerm, existing.limitsLabel),
          ],
        )
      else
        _ReviewCard(
          title: context.l10n.regulation,
          icon: _icon(_Step.regulation),
          onEdit: _busy ? null : () => _goTo(_Step.regulation),
          lines: [
            (context.l10n.regulationCode, or(_regCode.text)),
            (context.l10n.regulationName, or(_regNameAr.text)),
            (context.l10n.englishNameOptional, or(_regNameEn.text)),
            (context.l10n.studySystem, studySystemLabel(_system)),
            (context.l10n.regulationCourseCount, or(_courseCount.text)),
            (context.l10n.yearOfEffectOptional, or(_year.text)),
          ],
        ),
      if (existing == null)
        _ReviewCard(
          title: context.l10n.creditLimitsPerTerm,
          icon: _icon(_Step.limits),
          onEdit: _busy ? null : () => _goTo(_Step.limits),
          lines: [
            (context.l10n.normalMaximum, or(_default.text)),
            (
              context.l10n.maximumForHighGpaStudents,
              '${or(_high.text)} (≥ ${or(_threshold.text)})',
            ),
            (context.l10n.maximumInTheSummerSemester, or(_summer.text)),
            (
              context.l10n.maximumForLowGpaOptional,
              '${or(_low.text)} (< ${or(_lowThreshold.text)})',
            ),
            (context.l10n.summerMaximumForAGpa, or(_summerLow.text)),
          ],
        ),
      _ReviewCard(
        title: context.l10n.program,
        icon: _icon(_Step.program),
        onEdit: _busy ? null : () => _goTo(_Step.program),
        lines: [
          (context.l10n.programCode, or(_progCode.text)),
          (context.l10n.programName, or(_progNameAr.text)),
          (context.l10n.englishName, or(_progNameEn.text)),
          (context.l10n.totalGraduationCredits, or(_credits.text)),
        ],
      ),
      _ReviewCard(
        title: context.l10n.planSheet,
        icon: _icon(_Step.sheet),
        onEdit: _busy ? null : () => _goTo(_Step.sheet),
        lines: [
          (context.l10n.chooseAFile, _fileName ?? '—'),
          (planSheetSpec.unit, '${_rows.length}'),
        ],
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldGrid(spacing: 16, children: cards),
        if (report != null) ...[
          const SizedBox(height: 20),
          ..._checkResult(context, report),
        ],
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
  }) => TextFormField(
    key: key == null ? null : Key(key),
    controller: controller,
    textDirection: ltr ? TextDirection.ltr : null,
    textInputAction: TextInputAction.next,
    decoration: InputDecoration(labelText: label, helperText: helper),
    validator: required
        ? (v) => v == null || v.trim().isEmpty ? context.l10n.required : null
        : null,
  );

  Widget _decimal(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textDirection: TextDirection.ltr,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          helperText: context.l10n.from0To4,
        ),
        validator: (v) {
          final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
          return n == null || n < 0 || n > 4
              ? context.l10n.aNumberFrom0To
              : null;
        },
      );

  List<Widget> _checkResult(BuildContext context, ImportReport report) {
    final theme = Theme.of(context);

    if (report.allValid) {
      return [
        _Banner(
          key: const Key('wiz-valid'),
          status: UiStatus.available,
          text: context.l10n.thePlanIsValidTotal(
            report.total,
            planSheetSpec.unit,
            report.planCredits ?? 0,
            report.programCredits ?? 0,
          ),
        ),
        if (report.planCourses != null && report.courseCount != null) ...[
          const SizedBox(height: 8),
          _Banner(
            status: UiStatus.available,
            text: context.l10n.planCourseCountLine(
              report.planCourses!,
              report.courseCount!,
            ),
          ),
        ],
      ];
    }
    return [
      _Banner(
        key: const Key('wiz-invalid'),
        status: UiStatus.rejected,
        text: context.l10n.problemsFixTheDataOr(report.failed),
      ),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            for (final r in report.errors)
              ListTile(
                dense: true,
                leading: Text(
                  r.row == 0 ? '—' : '${r.row}',
                  style: theme.textTheme.labelLarge,
                ),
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
}

/// شريط الخطوات فوق: رقم واسم كل خطوة، والخط بينهم بيتلون لحد الخطوة الحالية.
class _StepsBar extends StatelessWidget {
  const _StepsBar({
    required this.steps,
    required this.current,
    required this.reached,
    required this.onTap,
  });

  final List<(String, IconData)> steps;
  final int current;
  final int reached;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // لو المساحة مش كفاية: اسم الخطوة الحالية بس، والباقي أرقام
          final compact = constraints.maxWidth < steps.length * 190;
          return Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: i <= current
                          ? context.brand.ink
                          : context.brand.hairline,
                    ),
                  ),
                InkWell(
                  key: Key('wiz-step-$i'),
                  customBorder: Brand.shape(size: Brand.cutSmall),
                  onTap: onTap == null || i > reached ? null : () => onTap!(i),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 34,
                          height: 34,
                          // رقم الخطوة في معيّن مقصوص: المنتهية بالحبر، والحالية بحد الختم
                          decoration: ShapeDecoration(
                            color: i < current
                                ? context.brand.ink
                                : i == current
                                ? context.brand.paperRaised
                                : context.brand.paperSunken,
                            shape: Brand.facet(
                              size: 9,
                              side: i == current
                                  ? BorderSide(
                                      color: context.brand.seal,
                                      width: 2,
                                    )
                                  : BorderSide.none,
                            ),
                          ),
                          child: Center(
                            child: i < current
                                ? Icon(
                                    Icons.check,
                                    size: 18,
                                    color: scheme.onPrimary,
                                  )
                                : Text(
                                    '${i + 1}',
                                    style:
                                        Brand.numeric(
                                          theme.textTheme.labelLarge,
                                        ).copyWith(
                                          color: i == current
                                              ? context.brand.seal
                                              : context.brand.muted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                          ),
                        ),
                        if (!compact || i == current) ...[
                          const SizedBox(width: 8),
                          Text(
                            steps[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: i == current
                                  ? scheme.primary
                                  : i <= reached
                                  ? scheme.onSurface
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// الحقول في عمودين على الشاشات العريضة، وعمود واحد على الموبايل.
class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.children, this.spacing = 20});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 620 ? 2 : 1;
      final width = (constraints.maxWidth - (columns - 1) * spacing) / columns;
      return Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: [for (final c in children) SizedBox(width: width, child: c)],
      );
    },
  );
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.icon,
    required this.lines,
    required this.onEdit,
    this.editable = true,
  });

  final String title;
  final IconData icon;
  final List<(String, String)> lines;
  final VoidCallback? onEdit;

  /// false: من غير زرار "تعديل" (زي اللائحة الموجودة لما بنضيف برنامج تحتها).
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
                if (editable)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(context.l10n.wizEdit),
                  )
                else
                  const SizedBox(height: 40),
              ],
            ),
            const SizedBox(height: 4),
            for (final (label, value) in lines)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8, top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(label, style: muted)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.status, required this.text});

  final UiStatus status;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: Brand.tint(status.color(context), alpha: 0.09),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(status.icon, color: status.color(context), size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: status.color(context)),
          ),
        ),
      ],
    ),
  );
}

/// نتيجة مراجعة الورقة: ملخص بالأرقام، وبعده الأخطاء (بتمنع تكمل) والملاحظات (لبس محتمل).
class _SheetReviewPanel extends StatelessWidget {
  const _SheetReviewPanel({required this.review});

  final PlanSheetReview review;

  static String message(BuildContext context, SheetIssue i) {
    final l = context.l10n;
    final code = i.code ?? '';
    final other = i.other ?? '';
    return switch (i.kind) {
      SheetIssueKind.missingCode => l.sheetIssueMissingCode,
      SheetIssueKind.missingTitle => l.sheetIssueMissingTitle(code),
      SheetIssueKind.duplicateCode => l.sheetIssueDuplicateCode(
        code,
        i.a ?? '',
      ),
      SheetIssueKind.duplicateGroup => l.sheetIssueDuplicateGroup(code),
      SheetIssueKind.badCredits => l.sheetIssueBadCredits(code),
      SheetIssueKind.badYear => l.sheetIssueBadYear(code),
      SheetIssueKind.badTerm => l.sheetIssueBadTerm(code),
      SheetIssueKind.badPhase => l.sheetIssueBadPhase(code),
      SheetIssueKind.unknownGroup => l.sheetIssueUnknownGroup(code, other),
      SheetIssueKind.selfPrerequisite => l.sheetIssueSelfPrerequisite(code),
      SheetIssueKind.cycle => l.sheetIssueCycle(other),
      SheetIssueKind.prerequisiteOutside => l.sheetIssuePrerequisiteOutside(
        code,
        other,
      ),
      SheetIssueKind.prerequisiteNotEarlier =>
        l.sheetIssuePrerequisiteNotEarlier(code, other),
      SheetIssueKind.emptyGroup => l.sheetIssueEmptyGroup(code),
      SheetIssueKind.groupShort => l.sheetIssueGroupShort(
        code,
        i.a ?? 0,
        i.b ?? 0,
      ),
      SheetIssueKind.sampleTemplate => l.sheetIssueSampleTemplate,
      SheetIssueKind.placeholderCode => l.sheetIssuePlaceholderCode(code),
      SheetIssueKind.noPlace => l.sheetIssueNoPlace(i.a ?? 0, other),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final errors = review.errors;
    final warnings = review.warnings;

    Widget issue(SheetIssue i) {
      final status = i.level == SheetIssueLevel.error
          ? UiStatus.rejected
          : UiStatus.pending;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(status.icon, size: 18, color: status.color(context)),
            const SizedBox(width: 8),
            if (i.row != null)
              SizedBox(
                width: 64,
                child: Text(
                  context.l10n.sheetReviewRow(i.row!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: brand.muted,
                  ),
                ),
              ),
            Expanded(
              child: Text(
                message(context, i),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      key: const Key('wiz-sheet-review'),
      padding: const EdgeInsets.all(Brand.space4),
      decoration: Brand.panel(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandSectionTitle(context.l10n.sheetReviewTitle),
          const SizedBox(height: Brand.space2),
          Text(
            context.l10n.sheetReviewSummary(
              review.courses,
              review.groups,
              review.planCredits,
            ),
            style: theme.textTheme.titleSmall,
          ),
          if (review.trainings > 0)
            Text(
              context.l10n.sheetReviewTrainings(review.trainings),
              style: theme.textTheme.bodySmall?.copyWith(color: brand.muted),
            ),
          const SizedBox(height: Brand.space3),
          if (errors.isEmpty && warnings.isEmpty)
            _Banner(
              status: UiStatus.available,
              text: context.l10n.sheetReviewClean,
            ),
          if (errors.isNotEmpty) ...[
            _Banner(
              key: const Key('wiz-sheet-errors'),
              status: UiStatus.rejected,
              text: context.l10n.sheetReviewErrors(errors.length),
            ),
            const SizedBox(height: Brand.space2),
            for (final i in errors.take(40)) issue(i),
          ],
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: Brand.space3),
            _Banner(
              key: const Key('wiz-sheet-warnings'),
              status: UiStatus.pending,
              text: context.l10n.sheetReviewWarnings(warnings.length),
            ),
            const SizedBox(height: Brand.space2),
            for (final i in warnings.take(40)) issue(i),
          ],
        ],
      ),
    );
  }
}
