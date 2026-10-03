import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';

/// إضافة لائحة ([regulation] = null) أو تعديل لائحة موجودة. بيرجّع true لو اتحفظ أو اتحذف.
Future<bool> showRegulationFormDialog(BuildContext context,
        {Regulation? regulation}) async =>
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
      text: widget.regulation?.effectiveYear?.toString());
  late final _default = TextEditingController(
      text: '${widget.regulation?.maxCreditsDefault ?? 18}');
  late final _high =
      TextEditingController(text: '${widget.regulation?.maxCreditsHigh ?? 21}');
  late final _threshold = TextEditingController(
      text: (widget.regulation?.highGpaThreshold ?? 3.0).toStringAsFixed(2));
  late final _summer = TextEditingController(
      text: '${widget.regulation?.maxCreditsSummer ?? 9}');
  late final _low = TextEditingController(
      text: widget.regulation?.maxCreditsLow?.toString());
  late final _lowThreshold = TextEditingController(
      text: (widget.regulation?.lowGpaThreshold ?? 2.0).toStringAsFixed(2));
  late final _summerLow = TextEditingController(
      text: widget.regulation?.maxCreditsSummerLow?.toString());

  bool get _editing => widget.regulation != null;

  @override
  void dispose() {
    for (final c in [
      _code, _nameAr, _nameEn, _year, _default, _high, _threshold, _summer,
      _low, _lowThreshold, _summerLow,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final result = await ref.read(catalogActionsProvider).saveRegulation(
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
          lowThreshold:
              double.parse(_lowThreshold.text.trim().replaceAll(',', '.')),
          maxSummerLow: IntField.parse(_summerLow),
        );
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    return FormDialogFrame(
      title: _editing ? 'تعديل لائحة' : 'لائحة جديدة',
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref.read(catalogActionsProvider).deleteRegulation(widget.regulation!.id)
          : null,
      deleteTitle: 'حذف لائحة',
      deleteMessage: 'سيتم حذف لائحة ${widget.regulation?.nameAr}. '
          'لا يمكن حذف لائحة لها برامج.',
      children: [
        TextFormField(
          key: const Key('reg-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'كود اللائحة', helperText: 'مثال: R2007'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('reg-name-ar'),
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'اسم اللائحة'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الاسم بالإنجليزية (اختياري)'),
        ),
        const SizedBox(height: 12),
        IntField(controller: _year, label: 'سنة التطبيق (اختياري)', required: false),
        const SizedBox(height: 16),
        Text('حدود الساعات في الترم',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        IntField(key: const Key('reg-default'), controller: _default, label: 'الحد الأقصى العادي'),
        const SizedBox(height: 12),
        IntField(key: const Key('reg-high'), controller: _high, label: 'الحد الأقصى لأصحاب المعدل العالي'),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('reg-threshold'),
          controller: _threshold,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
              labelText: 'المعدل المطلوب للحد الأعلى', helperText: 'من 0 إلى 4'),
          validator: (v) {
            final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
            return n == null || n < 0 || n > 4 ? 'رقم من 0 إلى 4' : null;
          },
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('reg-summer'),
          controller: _summer,
          label: 'الحد الأقصى في الفصل الصيفي',
        ),
        const SizedBox(height: 16),
        Text('حدود إضافية (اختيارية)',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'لو فاضية بتتطبق الحدود العادية. مثال لائحة 2022: 14 ساعة لمعدل أقل من 2.0، '
          'و8 ساعات في الصيفي لمعدل أقل من 3.0.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        IntField(
          key: const Key('reg-low'),
          controller: _low,
          label: 'الحد الأقصى للمعدل المنخفض',
          required: false,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('reg-low-threshold'),
          controller: _lowThreshold,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
              labelText: 'المعدل الأقل منه يُعتبر منخفضًا', helperText: 'من 0 إلى 4'),
          validator: (v) {
            final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
            return n == null || n < 0 || n > 4 ? 'رقم من 0 إلى 4' : null;
          },
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('reg-summer-low'),
          controller: _summerLow,
          label: 'الحد الأقصى في الصيفي للمعدل الأقل من العالي',
          required: false,
          submitOnEnter: true,
        ),
      ],
    );
  }
}
