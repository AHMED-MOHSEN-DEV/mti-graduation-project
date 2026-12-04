import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';
import 'departments_dialog.dart';
import '../../../../core/l10n/l10n.dart';

/// إضافة برنامج ([program] = null) أو تعديل برنامج موجود.
/// [regulationId] هي اللائحة الافتراضية عند الإضافة. [onSaved] بتتنادى بـ id البرنامج بعد الحفظ.
/// بيرجّع true لو اتحفظ أو اتحذف.
Future<bool> showProgramFormDialog(
  BuildContext context, {
  ProgramOption? program,
  int? regulationId,
  void Function(int id)? onSaved,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => ProgramFormDialog(
          program: program, regulationId: regulationId, onSaved: onSaved),
    ) ??
    false;

class ProgramFormDialog extends ConsumerStatefulWidget {
  const ProgramFormDialog({
    super.key,
    this.program,
    this.regulationId,
    this.onSaved,
  });

  final ProgramOption? program;
  final int? regulationId;
  final void Function(int id)? onSaved;

  @override
  ConsumerState<ProgramFormDialog> createState() => _ProgramFormDialogState();
}

class _ProgramFormDialogState extends ConsumerState<ProgramFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.program?.code);
  late final _nameAr = TextEditingController(text: widget.program?.nameAr);
  late final _nameEn = TextEditingController(text: widget.program?.nameEn);
  late final _total =
      TextEditingController(text: widget.program?.totalCredits.toString());
  late final _terms = TextEditingController(
      text: '${widget.program?.maxMainTerms ?? 20}');
  late final _min = TextEditingController(
      text: widget.program?.minCreditsPerTerm?.toString());
  late int? _regulationId = widget.program?.regulationId ?? widget.regulationId;
  late int? _departmentId = widget.program?.departmentId ?? _onlyDepartment();

  /// برنامج جديد: لو فيه قسم واحد بس بيتختار لوحده.
  int? _onlyDepartment() {
    final departments = ref.read(departmentsProvider).value ?? const [];
    return departments.length == 1 ? departments.single.id : null;
  }

  bool get _editing => widget.program != null;

  @override
  void dispose() {
    for (final c in [_code, _nameAr, _nameEn, _total, _terms, _min]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final result = await ref.read(catalogActionsProvider).saveProgram(
          id: widget.program?.id,
          regulationId: _regulationId!,
          code: _code.text,
          nameAr: _nameAr.text,
          nameEn: _nameEn.text,
          totalCredits: IntField.parse(_total)!,
          maxTerms: IntField.parse(_terms)!,
          minCredits: IntField.parse(_min),
        );
    if (!result.ok || result.id == null) return result.result;
    // القسم بيتحفظ بعد البرنامج (sm_set_program_department)
    if (_departmentId != widget.program?.departmentId) {
      final code = await ref
          .read(catalogActionsProvider)
          .setProgramDepartment(result.id!, _departmentId);
      if (code != 'ok') return code;
    }
    widget.onSaved?.call(result.id!);
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    final regulations =
        ref.watch(regulationsProvider).value ?? const <Regulation>[];
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];

    return FormDialogFrame(
      title: _editing ? context.l10n.editProgram : context.l10n.newProgram,
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref.read(catalogActionsProvider).deleteProgram(widget.program!.id)
          : null,
      deleteTitle: context.l10n.deleteProgram,
      deleteMessage: context.l10n.theProgramAndItsStudy(widget.program?.displayName ?? ''),
      children: [
        DropdownButtonFormField<int>(
          key: const Key('program-regulation'),
          initialValue: regulations.any((r) => r.id == _regulationId) ? _regulationId : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.regulation),
          onChanged: (id) => setState(() => _regulationId = id),
          validator: (v) => v == null ? context.l10n.chooseTheRegulation : null,
          items: [
            for (final r in regulations)
              DropdownMenuItem(value: r.id, child: Text('${r.code} · ${r.displayName}')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<int?>(
                key: const Key('program-department'),
                initialValue: departments.any((d) => d.id == _departmentId)
                    ? _departmentId
                    : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.l10n.department),
                onChanged: (id) => setState(() => _departmentId = id),
                items: [
                  DropdownMenuItem(value: null, child: Text(context.l10n.noDepartment)),
                  for (final d in departments)
                    DropdownMenuItem(value: d.id, child: Text('${d.code} · ${d.displayName}')),
                ],
              ),
            ),
            IconButton(
              key: const Key('manage-departments'),
              tooltip: context.l10n.manageDepartments,
              onPressed: () => showDepartmentsDialog(context),
              icon: const Icon(Icons.account_tree_outlined),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('program-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.programCode, helperText: context.l10n.exampleComm),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('program-name-ar'),
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.programName),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('program-name-en'),
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.englishName),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        IntField(
            key: const Key('program-total'),
            controller: _total,
            label: context.l10n.totalGraduationCredits),
        const SizedBox(height: 12),
        IntField(controller: _terms, label: context.l10n.maximumNumberOfMainSemesters),
        const SizedBox(height: 12),
        IntField(
          controller: _min,
          label: context.l10n.minimumCreditsPerTermOptional,
          helper: context.l10n.leaveEmptyIfTheRegulation,
          required: false,
          submitOnEnter: true,
        ),
      ],
    );
  }
}

/// نسخ برنامج بخطته ومجموعاته الاختيارية، عادة عشان لائحة جديدة قريبة من القديمة.
Future<bool> showDuplicateProgramDialog(
  BuildContext context, {
  required ProgramOption program,
  void Function(int id)? onCreated,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) =>
          DuplicateProgramDialog(program: program, onCreated: onCreated),
    ) ??
    false;

class DuplicateProgramDialog extends ConsumerStatefulWidget {
  const DuplicateProgramDialog({super.key, required this.program, this.onCreated});

  final ProgramOption program;
  final void Function(int id)? onCreated;

  @override
  ConsumerState<DuplicateProgramDialog> createState() =>
      _DuplicateProgramDialogState();
}

class _DuplicateProgramDialogState extends ConsumerState<DuplicateProgramDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController();
  late final _nameAr = TextEditingController(text: widget.program.nameAr);
  late final _nameEn = TextEditingController(text: widget.program.nameEn);
  late int? _regulationId = widget.program.regulationId;

  @override
  void dispose() {
    _code.dispose();
    _nameAr.dispose();
    _nameEn.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final result = await ref.read(catalogActionsProvider).duplicateProgram(
          id: widget.program.id,
          regulationId: _regulationId!,
          code: _code.text,
          nameAr: _nameAr.text,
          nameEn: _nameEn.text,
        );
    if (result.ok && result.id != null) widget.onCreated?.call(result.id!);
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    final regulations =
        ref.watch(regulationsProvider).value ?? const <Regulation>[];

    return FormDialogFrame(
      title: context.l10n.copy2(widget.program.code),
      formKey: _formKey,
      onSubmit: _save,
      submitLabel: context.l10n.copy,
      children: [
        Text(
          context.l10n.allPlanCoursesWithTheir,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: const Key('duplicate-regulation'),
          initialValue: regulations.any((r) => r.id == _regulationId) ? _regulationId : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.theNewRegulation),
          onChanged: (id) => setState(() => _regulationId = id),
          validator: (v) => v == null ? context.l10n.chooseTheRegulation : null,
          items: [
            for (final r in regulations)
              DropdownMenuItem(value: r.id, child: Text('${r.code} · ${r.displayName}')),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('duplicate-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.newProgramCode),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.name),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => FormDialogFrameState.maybeOf(context)?.submit(),
          decoration: InputDecoration(labelText: context.l10n.englishName),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
      ],
    );
  }
}
