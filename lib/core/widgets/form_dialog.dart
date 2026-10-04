import 'package:flutter/material.dart';

import '../errors/rejection_messages.dart';
import '../theme/status_style.dart';
import '../../core/l10n/l10n.dart';

/// رسائل خاصة بتغيّر ترجمة كود معين في شاشات الكتالوج.
Map<String, String> get catalogMessages => {
      'not_found': tr.thisItemNoLongerExists,
    };

/// إطار موحد لنوافذ الإدخال: عنوان + حقول + حفظ (وحذف اختياري بتأكيد).
/// بيتولى حالة "جاري الحفظ" وعرض رسالة الرفض جوه النافذة نفسها عشان المستخدم يصلّح ويعيد.
///
/// [onSubmit] و [onDelete] بيرجّعوا كود النتيجة من الداتابيز: `ok` يقفل النافذة بـ true،
/// وغيره بيظهر كرسالة عربي. الحقول بتتشيك الأول بالـ [formKey].
class FormDialogFrame extends StatefulWidget {
  const FormDialogFrame({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSubmit,
    this.submitLabel,
    this.onDelete,
    this.deleteTitle,
    this.deleteMessage,
    this.messages,
    this.width = 460,
    this.extraActions = const [],
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final Future<String> Function() onSubmit;
  final String? submitLabel;
  final Future<String> Function()? onDelete;
  final String? deleteTitle;
  final String? deleteMessage;
  /// رسائل خاصة بالنافذة دي؛ الباقي من [catalogMessages] ثم رسائل الرفض العامة.
  final Map<String, String>? messages;
  final double width;

  /// أزرار زيادة بجانب إلغاء وحفظ (مثلًا "نسخ").
  final List<Widget> extraActions;

  @override
  State<FormDialogFrame> createState() => FormDialogFrameState();
}

class FormDialogFrameState extends State<FormDialogFrame> {
  bool _busy = false;
  String? _error;

  /// الإطار اللي حوالين الـ [context] (الحقول بتستخدمه عشان Enter يحفظ).
  static FormDialogFrameState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<FormDialogFrameState>();

  Future<void> _run(Future<String> Function() action) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final code = await action();
      if (code == 'ok') {
        navigator.pop(true);
        return;
      }
      _error = widget.messages?[code] ?? catalogMessages[code] ?? rejectionMessage(code);
    } catch (_) {
      _error = l10n.couldntReachTheServerPlease;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> submit() async {
    if (_busy || !widget.formKey.currentState!.validate()) return;
    await _run(widget.onSubmit);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.deleteTitle ?? context.l10n.confirmDeletion),
        content: Text(widget.deleteMessage ?? context.l10n.areYouSure),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            autofocus: true,
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _run(widget.onDelete!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(widget.title),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.width),
        child: SizedBox(
          width: widget.width,
          child: Form(
            key: widget.formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...widget.children,
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        key: const Key('form-error'),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: UiStatus.rejected.color(context)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton.icon(
            onPressed: _busy ? null : _delete,
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            icon: const Icon(Icons.delete_outline),
            label: Text(context.l10n.delete),
          ),
        ...widget.extraActions,
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(widget.submitLabel ?? context.l10n.save),
        ),
      ],
    );
  }
}

/// حقل نصي برقم صحيح. [required] = false يسمح بالفاضي (null).
class IntField extends StatelessWidget {
  const IntField({
    super.key,
    required this.controller,
    required this.label,
    this.required = true,
    this.helper,
    this.submitOnEnter = false,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final String? helper;

  /// آخر حقل في النافذة: Enter بيحفظ.
  final bool submitOnEnter;

  /// القيمة الرقمية، أو null لو فاضي أو مش رقم.
  static int? parse(TextEditingController c) => int.tryParse(c.text.trim());

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        textInputAction:
            submitOnEnter ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: submitOnEnter
            ? (_) => FormDialogFrameState.maybeOf(context)?.submit()
            : null,
        decoration: InputDecoration(labelText: label, helperText: helper),
        validator: (v) {
          final text = v?.trim() ?? '';
          if (text.isEmpty) return required ? context.l10n.required : null;
          return int.tryParse(text) == null ? context.l10n.wholeNumbersOnly : null;
        },
      );
}

/// حقل تاريخ بصيغة 2026-10-10 (بيتكتب أو بيتختار من التقويم).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;

  /// بتتنادى لما التاريخ يتغير من التقويم.
  final VoidCallback? onChanged;

  static final _pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// التاريخ (من غير وقت)، أو null لو فاضي أو مش صالح.
  static DateTime? parse(TextEditingController c) {
    final text = c.text.trim();
    if (!_pattern.hasMatch(text)) return null;
    final date = DateTime.tryParse(text);
    return date == null ? null : DateTime(date.year, date.month, date.day);
  }

  static String format(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.datetime,
        textDirection: TextDirection.ltr,
        textInputAction: TextInputAction.next,
        onChanged: (_) => onChanged?.call(),
        decoration: InputDecoration(
          labelText: label,
          hintText: 'yyyy-mm-dd',
          isDense: true,
          suffixIcon: IconButton(
            tooltip: context.l10n.pickFromTheCalendar,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: parse(controller) ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                controller.text = format(picked);
                onChanged?.call();
              }
            },
          ),
        ),
        validator: (v) =>
            parse(controller) == null ? context.l10n.dateFormat20261010 : null,
      );
}
