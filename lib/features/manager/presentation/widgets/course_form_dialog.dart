import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';
import '../../../../core/l10n/l10n.dart';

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
  late final _credits = TextEditingController(
    text: widget.course?.credits.toString(),
  );
  late final _lecture = TextEditingController(
    text: '${widget.course?.lectureHours ?? 0}',
  );
  late final _exercise = TextEditingController(
    text: '${widget.course?.exerciseHours ?? 0}',
  );
  late final _lab = TextEditingController(
    text: '${widget.course?.labHours ?? 0}',
  );
  late String _kind = widget.course?.kind ?? 'regular';
  late bool _countsInGpa = widget.course?.countsInGpa ?? true;
  late final _minEarned = TextEditingController(
    text: widget.course?.minEarnedCredits?.toString(),
  );

  bool get _editing => widget.course != null;

  @override
  void dispose() {
    for (final c in [
      _code,
      _title,
      _credits,
      _lecture,
      _exercise,
      _lab,
      _minEarned,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final result = await ref
        .read(catalogActionsProvider)
        .saveCourse(
          id: widget.course?.id,
          code: _code.text,
          title: _title.text,
          credits: IntField.parse(_credits)!,
          lectureHours: IntField.parse(_lecture) ?? 0,
          exerciseHours: IntField.parse(_exercise) ?? 0,
          labHours: IntField.parse(_lab) ?? 0,
          kind: _kind,
          countsInGpa: _countsInGpa,
          minEarnedCredits: IntField.parse(_minEarned),
          setMinEarnedCredits:
              IntField.parse(_minEarned) != widget.course?.minEarnedCredits,
        );
    if (result.ok && result.id != null) widget.onSaved?.call(result.id!);
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    return FormDialogFrame(
      title: _editing ? context.l10n.editCourse2 : context.l10n.newCourse,
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () =>
                ref.read(catalogActionsProvider).deleteCourse(widget.course!.id)
          : null,
      deleteTitle: context.l10n.deleteCourse,
      deleteMessage: context.l10n.willBeRemovedFromEvery(
        widget.course?.code ?? '',
      ),
      children: [
        if (_editing) _SharedCourseNote(widget.course!.id),
        TextFormField(
          key: const Key('course-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: context.l10n.courseCode,
            helperText: context.l10n.exampleMath101,
          ),
          validator: (v) =>
              v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('course-title'),
          controller: _title,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.courseName),
          validator: (v) =>
              v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('course-credits'),
          controller: _credits,
          label: context.l10n.creditHours,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: IntField(
                controller: _lecture,
                label: context.l10n.lecture,
                required: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IntField(
                controller: _exercise,
                label: context.l10n.tutorial,
                required: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: IntField(
                controller: _lab,
                label: context.l10n.lab,
                required: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: const Key('course-kind'),
          initialValue: _kind,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.courseType),
          onChanged: (k) => setState(() => _kind = k ?? _kind),
          items: [
            for (final e in courseKinds.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
        ),
        SwitchListTile(
          key: const Key('course-gpa'),
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.countsTowardTheGpa),
          value: _countsInGpa,
          onChanged: (v) => setState(() => _countsInGpa = v),
        ),
        IntField(
          key: const Key('course-min-earned'),
          controller: _minEarned,
          label: context.l10n.courseMinEarnedCredits,
          helper: context.l10n.courseMinEarnedCreditsHelp,
          required: false,
          submitOnEnter: true,
        ),
      ],
    );
  }
}

/// تنبيه إن المادة مشتركة بين أكتر من خطة، فتعديل بياناتها بيأثر على كلها.
class _SharedCourseNote extends ConsumerWidget {
  const _SharedCourseNote(this.courseId);

  final int courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programs =
        ref.watch(courseProgramsProvider(courseId)).value ?? const <String>[];
    if (programs.length < 2) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        key: const Key('course-shared-note'),
        padding: const EdgeInsets.all(12),
        decoration: ShapeDecoration(
          color: theme.colorScheme.secondaryContainer,
          shape: Brand.shape(),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 20,
              color: theme.colorScheme.onSecondaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.courseSharedWarning(programs.join('، ')),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
