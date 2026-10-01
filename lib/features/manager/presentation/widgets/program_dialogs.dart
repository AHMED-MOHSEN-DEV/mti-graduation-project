import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';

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
    if (result.ok && result.id != null) widget.onSaved?.call(result.id!);
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    final regulations =
        ref.watch(regulationsProvider).value ?? const <Regulation>[];

    return FormDialogFrame(
      title: _editing ? 'تعديل برنامج' : 'برنامج جديد',
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref.read(catalogActionsProvider).deleteProgram(widget.program!.id)
          : null,
      deleteTitle: 'حذف برنامج',
      deleteMessage: 'سيتم حذف برنامج ${widget.program?.nameAr} وخطته الدراسية '
          'ومجموعاته الاختيارية. لا يمكن حذف برنامج فيه طلاب.',
      children: [
        DropdownButtonFormField<int>(
          key: const Key('program-regulation'),
          initialValue: regulations.any((r) => r.id == _regulationId) ? _regulationId : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'اللائحة'),
          onChanged: (id) => setState(() => _regulationId = id),
          validator: (v) => v == null ? 'اختر اللائحة' : null,
          items: [
            for (final r in regulations)
              DropdownMenuItem(value: r.id, child: Text('${r.code} · ${r.nameAr}')),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('program-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'كود البرنامج', helperText: 'مثال: COMM'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('program-name-ar'),
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'اسم البرنامج'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('program-name-en'),
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الاسم بالإنجليزية'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        IntField(
            key: const Key('program-total'),
            controller: _total,
            label: 'إجمالي ساعات التخرج'),
        const SizedBox(height: 12),
        IntField(controller: _terms, label: 'أقصى عدد فصول رئيسية للدراسة'),
        const SizedBox(height: 12),
        IntField(
          controller: _min,
          label: 'أقل ساعات في الترم (اختياري)',
          helper: 'سيبه فاضي لو اللائحة لم تحدده',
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
      title: 'نسخ ${widget.program.code}',
      formKey: _formKey,
      onSubmit: _save,
      submitLabel: 'نسخ',
      children: [
        Text(
          'بتتنسخ كل مواد الخطة بأماكنها والمجموعات الاختيارية، وبعد كده تعدّل النسخة براحتك '
          'من غير ما تأثر على الأصل.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          key: const Key('duplicate-regulation'),
          initialValue: regulations.any((r) => r.id == _regulationId) ? _regulationId : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'اللائحة الجديدة'),
          onChanged: (id) => setState(() => _regulationId = id),
          validator: (v) => v == null ? 'اختر اللائحة' : null,
          items: [
            for (final r in regulations)
              DropdownMenuItem(value: r.id, child: Text('${r.code} · ${r.nameAr}')),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('duplicate-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'كود البرنامج الجديد'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الاسم'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => FormDialogFrameState.maybeOf(context)?.submit(),
          decoration: const InputDecoration(labelText: 'الاسم بالإنجليزية'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
      ],
    );
  }
}
