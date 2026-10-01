import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';

/// إضافة مادة ([course] = null) أو تعديل مادة موجودة.
/// المادة بتتشارك بين كل البرامج اللي هي في خطتها، فالتعديل بيظهر في كلها.
/// [onSaved] بتتنادى بـ id المادة بعد الحفظ. بيرجّع true لو اتحفظت أو اتحذفت.
Future<bool> showCourseFormDialog(
  BuildContext context, {
  CourseInfo? course,
  void Function(int id)? onSaved,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => CourseFormDialog(course: course, onSaved: onSaved),
    ) ??
    false;

class CourseFormDialog extends ConsumerStatefulWidget {
  const CourseFormDialog({super.key, this.course, this.onSaved});

  final CourseInfo? course;
  final void Function(int id)? onSaved;

  @override
  ConsumerState<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends ConsumerState<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.course?.code);
  late final _title = TextEditingController(text: widget.course?.title);
  late final _credits =
      TextEditingController(text: widget.course?.credits.toString());
  late final _lecture =
      TextEditingController(text: '${widget.course?.lectureHours ?? 0}');
  late final _exercise =
      TextEditingController(text: '${widget.course?.exerciseHours ?? 0}');
  late final _lab = TextEditingController(text: '${widget.course?.labHours ?? 0}');
  late String _kind = widget.course?.kind ?? 'regular';
  late bool _countsInGpa = widget.course?.countsInGpa ?? true;

  bool get _editing => widget.course != null;

  @override
  void dispose() {
    for (final c in [_code, _title, _credits, _lecture, _exercise, _lab]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final result = await ref.read(catalogActionsProvider).saveCourse(
          id: widget.course?.id,
          code: _code.text,
          title: _title.text,
          credits: IntField.parse(_credits)!,
          lectureHours: IntField.parse(_lecture) ?? 0,
          exerciseHours: IntField.parse(_exercise) ?? 0,
          labHours: IntField.parse(_lab) ?? 0,
          kind: _kind,
          countsInGpa: _countsInGpa,
        );
    if (result.ok && result.id != null) widget.onSaved?.call(result.id!);
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    return FormDialogFrame(
      title: _editing ? 'تعديل مادة' : 'مادة جديدة',
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref.read(catalogActionsProvider).deleteCourse(widget.course!.id)
          : null,
      deleteTitle: 'حذف مادة',
      deleteMessage: 'سيتم حذف ${widget.course?.code} من كل الخطط والمتطلبات. '
          'لا يمكن حذف مادة عليها سكاشن أو درجات.',
      children: [
        TextFormField(
          key: const Key('course-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'كود المادة', helperText: 'مثال: MATH 101'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('course-title'),
          controller: _title,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'اسم المادة'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        IntField(key: const Key('course-credits'), controller: _credits, label: 'الساعات المعتمدة'),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: IntField(controller: _lecture, label: 'محاضرة', required: false)),
            const SizedBox(width: 8),
            Expanded(child: IntField(controller: _exercise, label: 'تمارين', required: false)),
            const SizedBox(width: 8),
            Expanded(
              child: IntField(
                  controller: _lab, label: 'معمل', required: false, submitOnEnter: true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: const Key('course-kind'),
          initialValue: _kind,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'نوع المادة'),
          onChanged: (k) => setState(() => _kind = k ?? _kind),
          items: [
            for (final e in courseKinds.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
        ),
        SwitchListTile(
          key: const Key('course-gpa'),
          contentPadding: EdgeInsets.zero,
          title: const Text('تدخل في حساب المعدل'),
          value: _countsInGpa,
          onChanged: (v) => setState(() => _countsInGpa = v),
        ),
      ],
    );
  }
}
