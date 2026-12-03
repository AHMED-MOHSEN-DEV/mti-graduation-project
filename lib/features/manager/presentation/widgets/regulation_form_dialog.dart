import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/providers/admin_providers.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// إضافة لائحة ([regulation] = null) أو تعديل لائحة موجودة. بيرجّع true لو اتحفظ أو اتحذف.
Future<bool> showRegulationFormDialog(
  BuildContext context, {
  Regulation? regulation,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => RegulationFormDialog(regulation: regulation),
    ) ??
    false;

class RegulationFormDialog extends ConsumerStatefulWidget {
  const RegulationFormDialog({super.key, this.regulation});

  final Regulation? regulation;

  @override
  ConsumerState<RegulationFormDialog> createState() =>
      _RegulationFormDialogState();
}

class _RegulationFormDialogState extends ConsumerState<RegulationFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.regulation?.code);
  late final _nameAr = TextEditingController(text: widget.regulation?.nameAr);
  late final _nameEn = TextEditingController(text: widget.regulation?.nameEn);
  late final _year = TextEditingController(
    text: widget.regulation?.effectiveYear?.toString(),
  );
  late final _default = TextEditingController(
    text: '${widget.regulation?.maxCreditsDefault ?? 18}',
  );
  late final _high = TextEditingController(
    text: '${widget.regulation?.maxCreditsHigh ?? 21}',
  );
  late final _threshold = TextEditingController(
    text: (widget.regulation?.highGpaThreshold ?? 3.0).toStringAsFixed(2),
  );
  late final _summer = TextEditingController(
    text: '${widget.regulation?.maxCreditsSummer ?? 9}',
  );
  late final _low = TextEditingController(
    text: widget.regulation?.maxCreditsLow?.toString(),
  );
  late final _lowThreshold = TextEditingController(
    text: (widget.regulation?.lowGpaThreshold ?? 2.0).toStringAsFixed(2),
  );
  late final _summerLow = TextEditingController(
    text: widget.regulation?.maxCreditsSummerLow?.toString(),
  );
  late final _warning = TextEditingController(
    text: (widget.regulation?.warningGpaThreshold ?? 2.0).toStringAsFixed(2),
  );
  late final _levels = [
    for (final v
        in widget.regulation?.levelThresholds ?? const [20, 40, 60, 80])
      TextEditingController(text: '$v'),
  ];

  late String _system = widget.regulation?.studySystem ?? studySystems.first;
  late final _courseCount = TextEditingController(
    text: widget.regulation?.courseCount?.toString(),
  );

  late final _improvements = TextEditingController(
    text: widget.regulation?.maxImprovements?.toString(),
  );
  late String? _retakeCap = widget.regulation?.retakeMaxGrade;

  /// التقديرات المختارة. null = كل جدول التقديرات (لائحة جديدة أو لائحة مش محددة تقديراتها).
  late Set<String>? _letters = widget.regulation?.gradeLetters?.toSet();

  /// تقديرات مش تقديرات نجاح بنقاط (مينفعش تبقى حد للإعادة ولا تكفي لوحدها).
  static const _nonGraded = {'F', 'FW', 'I', 'W', 'IP', 'P'};

  bool _lettersValid(Set<String> letters) =>
      letters.contains('F') && letters.any((g) => !_nonGraded.contains(g));

  bool get _editing => widget.regulation != null;

  @override
  void dispose() {
    for (final c in [
      _code,
      _nameAr,
      _nameEn,
      _year,
      _default,
      _high,
      _threshold,
      _summer,
      _low,
      _lowThreshold,
      _summerLow,
      _warning,
      _improvements,
      _courseCount,
      ..._levels,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final all = ref.read(allGradesProvider).value ?? const <String>[];
    final letters = _letters;
    if (letters != null && !_lettersValid(letters)) return 'invalid_grade';
    final result = await ref
        .read(catalogActionsProvider)
        .saveRegulation(
          id: widget.regulation?.id,
          code: _code.text,
          nameAr: _nameAr.text,
          nameEn: _nameEn.text,
          year: IntField.parse(_year),
          maxDefault: IntField.parse(_default)!,
          maxHigh: IntField.parse(_high)!,
          threshold: double.parse(_threshold.text.trim().replaceAll(',', '.')),
          maxSummer: IntField.parse(_summer)!,
          maxLow: IntField.parse(_low),
          lowThreshold: double.parse(
            _lowThreshold.text.trim().replaceAll(',', '.'),
          ),
          maxSummerLow: IntField.parse(_summerLow),
          warningThreshold: double.parse(
            _warning.text.trim().replaceAll(',', '.'),
          ),
          levelThresholds: [for (final c in _levels) IntField.parse(c)!],
          studySystem: _system,
          courseCount: IntField.parse(_courseCount),
          grading: RegulationGrading(
            gradeLetters: letters == null
                ? null
                : [
                    for (final g in all)
                      if (letters.contains(g)) g,
                  ],
            retakeMaxGrade: letters == null || letters.contains(_retakeCap)
                ? _retakeCap
                : null,
            maxImprovements: IntField.parse(_improvements),
          ),
        );
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    return FormDialogFrame(
      title: _editing
          ? context.l10n.editRegulation
          : context.l10n.newRegulation,
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref
                .read(catalogActionsProvider)
                .deleteRegulation(widget.regulation!.id)
          : null,
      deleteTitle: context.l10n.deleteRegulation,
      deleteMessage: context.l10n.theRegulationWillBeDeleted(
        widget.regulation?.displayName ?? '',
      ),
      children: [
        TextFormField(
          key: const Key('reg-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: context.l10n.regulationCode,
            helperText: context.l10n.exampleR2007,
          ),
          validator: (v) =>
              v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('reg-name-ar'),
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.regulationName),
          validator: (v) =>
              v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: context.l10n.englishNameOptional,
          ),
        ),
        const SizedBox(height: 12),
        IntField(
          controller: _year,
          label: context.l10n.yearOfEffectOptional,
          required: false,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: const Key('reg-system'),
          initialValue: _system,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.studySystem),
          onChanged: (v) => setState(() => _system = v ?? _system),
          items: [
            for (final s in studySystems)
              DropdownMenuItem(value: s, child: Text(studySystemLabel(s))),
          ],
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('reg-course-count'),
          controller: _courseCount,
          label: context.l10n.regulationCourseCount,
          required: false,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.creditLimitsPerTerm,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        IntField(
          key: const Key('reg-default'),
          controller: _default,
          label: context.l10n.normalMaximum,
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('reg-high'),
          controller: _high,
          label: context.l10n.maximumForHighGpaStudents,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('reg-threshold'),
          controller: _threshold,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: context.l10n.gpaRequiredForTheHigher,
            helperText: context.l10n.from0To4,
          ),
          validator: (v) {
            final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
            return n == null || n < 0 || n > 4
                ? context.l10n.aNumberFrom0To
                : null;
          },
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('reg-summer'),
          controller: _summer,
          label: context.l10n.maximumInTheSummerSemester,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.extraLimitsOptional,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.ifEmptyTheNormalLimits,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        IntField(
          key: const Key('reg-low'),
          controller: _low,
          label: context.l10n.maximumForLowGpa,
          required: false,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('reg-low-threshold'),
          controller: _lowThreshold,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: context.l10n.gpaBelowWhichCountsAs,
            helperText: context.l10n.from0To4,
          ),
          validator: (v) {
            final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
            return n == null || n < 0 || n > 4
                ? context.l10n.aNumberFrom0To
                : null;
          },
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('reg-summer-low'),
          controller: _summerLow,
          label: context.l10n.summerMaximumForAGpa2,
          required: false,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.regAcademicRules,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: const Key('reg-warning'),
          controller: _warning,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: context.l10n.regWarningThreshold,
            helperText: context.l10n.regWarningHelp,
          ),
          validator: (v) {
            final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
            return n == null || n < 0 || n > 4
                ? context.l10n.aNumberFrom0To
                : null;
          },
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.regLevelThresholds,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, c) in _levels.indexed)
              SizedBox(
                width: 104,
                child: TextFormField(
                  key: Key('reg-level-${i + 1}'),
                  controller: c,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  textInputAction: i == _levels.length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  onFieldSubmitted: i == _levels.length - 1
                      ? (_) => FormDialogFrameState.maybeOf(context)?.submit()
                      : null,
                  decoration: InputDecoration(
                    labelText: context.l10n.regLevelUpTo(i + 1),
                    isDense: true,
                  ),
                  validator: (_) => _levelsValid ? null : '',
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _levelsValid
              ? context.l10n.regLevelsHelp
              : context.l10n.regLevelsInvalid,
          key: const Key('reg-levels-help'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: _levelsValid
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(height: 16),
        ..._gradingFields(context),
      ],
    );
  }

  /// قواعد التقديرات: التقديرات المستخدمة، وحد الإعادة بعد الرسوب، وعدد مرات التحسين.
  List<Widget> _gradingFields(BuildContext context) {
    final theme = Theme.of(context);
    final all = ref.watch(allGradesProvider).value ?? const <String>[];
    final selected = _letters ?? all.toSet();
    final valid = all.isEmpty || _lettersValid(selected);
    final caps = [
      for (final g in all)
        if (selected.contains(g) && !_nonGraded.contains(g)) g,
    ];
    final cap = caps.contains(_retakeCap) ? _retakeCap : null;
    return [
      Text(context.l10n.regGradingRules, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      if (all.isNotEmpty) ...[
        Text(context.l10n.regGradeLetters, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final g in all)
              FilterChip(
                key: Key('reg-grade-$g'),
                label: Text(g, textDirection: TextDirection.ltr),
                selected: selected.contains(g),
                onSelected: (on) => setState(() {
                  final next = {...selected};
                  on ? next.add(g) : next.remove(g);
                  _letters = next.length == all.length ? null : next;
                }),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          valid
              ? context.l10n.regGradeLettersHelp
              : context.l10n.regGradeLettersInvalid,
          style: theme.textTheme.bodySmall?.copyWith(
            color: valid
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.error,
          ),
        ),
        const SizedBox(height: 12),
      ],
      DropdownButtonFormField<String?>(
        key: const Key('reg-retake-cap'),
        initialValue: cap,
        isExpanded: true,
        decoration: InputDecoration(labelText: context.l10n.regRetakeCap),
        onChanged: (g) => setState(() => _retakeCap = g),
        items: [
          DropdownMenuItem(value: null, child: Text(context.l10n.regNoCap)),
          for (final g in caps)
            DropdownMenuItem(
              value: g,
              child: Text(g, textDirection: TextDirection.ltr),
            ),
        ],
      ),
      const SizedBox(height: 12),
      IntField(
        key: const Key('reg-max-improvements'),
        controller: _improvements,
        label: context.l10n.regMaxImprovements,
        helper: context.l10n.regMaxImprovementsHelp,
        required: false,
        submitOnEnter: true,
      ),
    ];
  }

  /// النسب الأربعة أرقام صحيحة تصاعدية بين 1 و 99 (نفس شرط الداتابيز).
  bool get _levelsValid {
    final values = [for (final c in _levels) IntField.parse(c)];
    if (values.any((v) => v == null)) return false;
    for (var i = 0; i < values.length; i++) {
      if (values[i]! < 1 || values[i]! > 99) return false;
      if (i > 0 && values[i]! <= values[i - 1]!) return false;
    }
    return true;
  }
}
