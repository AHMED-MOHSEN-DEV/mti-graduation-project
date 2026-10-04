import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/semester_models.dart';
import '../../providers/operations_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// رسائل خاصة بالفصول (نفس الكود ممكن يتفسر غير كده في شاشات تانية).
Map<String, String> get _messages => {
  ...catalogMessages,
  'in_use': tr.aSemesterWithSectionsRegistration,
    };

/// إضافة فصل دراسي ([semester] = null) أو تعديله. بيرجّع true لو اتحفظ أو اتحذف.
Future<bool> showSemesterFormDialog(BuildContext context, {SemesterRow? semester}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => SemesterFormDialog(semester: semester),
    ) ??
    false;

class SemesterFormDialog extends ConsumerStatefulWidget {
  const SemesterFormDialog({super.key, this.semester});

  final SemesterRow? semester;

  @override
  ConsumerState<SemesterFormDialog> createState() => _SemesterFormDialogState();
}

class _SemesterFormDialogState extends ConsumerState<SemesterFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _year = TextEditingController(text: widget.semester?.academicYear);
  late final _starts = _date(widget.semester?.startsOn);
  late final _ends = _date(widget.semester?.endsOn);
  late final _opens = _date(widget.semester?.registrationOpens);
  late final _late = _date(widget.semester?.lateRegistrationEnd);
  late final _add = _date(widget.semester?.addDeadline);
  late final _drop = _date(widget.semester?.dropDeadline);
  late final _withdraw = _date(widget.semester?.withdrawDeadline);
  late String _term = widget.semester?.term ?? 'fall';
  late bool _isCurrent = widget.semester?.isCurrent ?? false;

  bool get _editing => widget.semester != null;

  static TextEditingController _date(DateTime? d) =>
      TextEditingController(text: d == null ? '' : DateField.format(d));

  @override
  void dispose() {
    for (final c in [_year, _starts, _ends, _opens, _late, _add, _drop, _withdraw]) {
      c.dispose();
    }
    super.dispose();
  }

  /// بيملا باقي المواعيد من بداية الدراسة (اقتراح يتعدل).
  void _suggest() {
    final start = DateField.parse(_starts);
    if (start == null) return;
    final s = suggestedSemesterDates(_term, start);
    _opens.text = DateField.format(s.registrationOpens);
    _late.text = DateField.format(s.lateRegistrationEnd);
    _add.text = DateField.format(s.addDeadline);
    _drop.text = DateField.format(s.dropDeadline);
    _withdraw.text = DateField.format(s.withdrawDeadline);
    _ends.text = DateField.format(s.endsOn);
    setState(() {});
  }

  Future<String> _save() async {
    final result = await ref.read(operationsActionsProvider).saveSemester(
          id: widget.semester?.id,
          academicYear: _year.text.trim(),
          term: _term,
          startsOn: DateField.parse(_starts)!,
          endsOn: DateField.parse(_ends)!,
          registrationOpens: DateField.parse(_opens)!,
          lateRegistrationEnd: DateField.parse(_late)!,
          addDeadline: DateField.parse(_add)!,
          dropDeadline: DateField.parse(_drop)!,
          withdrawDeadline: DateField.parse(_withdraw)!,
          isCurrent: _isCurrent,
        );
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FormDialogFrame(
      title: _editing ? context.l10n.editSemester : context.l10n.newSemester2,
      formKey: _formKey,
      messages: _messages,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref.read(operationsActionsProvider).deleteSemester(widget.semester!.id)
          : null,
      deleteTitle: context.l10n.deleteSemester,
      deleteMessage: context.l10n.semesterWillBeDeletedA(widget.semester == null ? '' : '${termLabel(widget.semester!.term)} ${widget.semester!.academicYear}'),
      width: 480,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('semester-year'),
                controller: _year,
                autofocus: true,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                    labelText: context.l10n.academicYear, hintText: '2026/2027', isDense: true),
                validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const Key('semester-term'),
                initialValue: _term,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.term, isDense: true),
                onChanged: (t) => setState(() => _term = t ?? _term),
                items: [
                  for (final t in const ['fall', 'spring', 'summer'])
                    DropdownMenuItem(value: t, child: Text(termLabel(t))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DateField(key: const Key('semester-starts'), controller: _starts, label: context.l10n.classesStart2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('suggest-dates'),
            onPressed: _suggest,
            icon: const Icon(Icons.auto_fix_high, size: 18),
            label: Text(context.l10n.fillInTheOtherDates),
          ),
        ),
        Text(context.l10n.theDatesCanBeEdited,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        DateField(key: const Key('semester-opens'), controller: _opens, label: context.l10n.registrationOpens2),
        const SizedBox(height: 10),
        DateField(key: const Key('semester-late'), controller: _late, label: context.l10n.lateRegistrationEnds),
        const SizedBox(height: 10),
        DateField(key: const Key('semester-add'), controller: _add, label: context.l10n.addDeadline2),
        const SizedBox(height: 10),
        DateField(key: const Key('semester-drop'), controller: _drop, label: context.l10n.dropDeadline2),
        const SizedBox(height: 10),
        DateField(key: const Key('semester-withdraw'), controller: _withdraw, label: context.l10n.withdrawDeadline2),
        const SizedBox(height: 10),
        DateField(key: const Key('semester-ends'), controller: _ends, label: context.l10n.semesterEnds2),
        SwitchListTile(
          key: const Key('semester-current'),
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.currentSemester),
          subtitle: Text(context.l10n.onlyOneSemesterIsCurrent),
          value: _isCurrent,
          onChanged: (v) => setState(() => _isCurrent = v),
        ),
      ],
    );
  }
}
