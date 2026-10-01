import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../../auth/data/user_role.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../manager/presentation/widgets/course_form_dialog.dart';
import '../../../manager/providers/catalog_providers.dart';
import '../../data/prerequisite_models.dart';
import '../../providers/admin_providers.dart';
import 'add_prerequisite_dialog.dart';

/// متطلبات مادة واحدة: إضافة، تعديل التقدير المطلوب، حذف.
/// بتتعرض كصفحة على الموبايل، وجنب القائمة على الديسكتوب.
class CoursePrerequisitesView extends ConsumerStatefulWidget {
  const CoursePrerequisitesView({super.key, required this.course});

  final CoursePrerequisites course;

  @override
  ConsumerState<CoursePrerequisitesView> createState() =>
      _CoursePrerequisitesViewState();
}

class _CoursePrerequisitesViewState
    extends ConsumerState<CoursePrerequisitesView> {
  bool _busy = false;

  // `not_found` هنا معناها إن المتطلب اتحذف من مكان تاني
  static const _messages = {
    'not_found': 'هذا المتطلب لم يعد موجودًا، تم تحديث القائمة',
  };

  CoursePrerequisites get _course => widget.course;

  Future<void> _run(
    Future<String> Function() action,
    String successMessage,
  ) async {
    setState(() => _busy = true);
    await runRegistrationAction(context,
        action: action, successMessage: successMessage, messages: _messages);
    if (mounted) setState(() => _busy = false);
  }

  /// بيانات المادة نفسها (الكود والساعات...) من الكتالوج. مسئول النظام بس.
  Future<void> _editCourse() async {
    final courses = await ref.read(catalogCoursesProvider.future);
    final info = courses.where((c) => c.id == _course.courseId).firstOrNull;
    if (info == null || !mounted) return;
    await showCourseFormDialog(context, course: info);
  }

  Future<void> _add() async {
    final picked = await showAddPrerequisiteDialog(context, _course);
    if (picked == null || !mounted) return;
    await _run(
      () => ref
          .read(prerequisiteActionsProvider)
          .add(_course.courseId, picked.course.courseId, picked.minGrade),
      'تمت إضافة ${picked.course.code} كمتطلب سابق لـ ${_course.code}',
    );
  }

  Future<void> _updateGrade(LinkedCourse p, String grade) => _run(
        () => ref
            .read(prerequisiteActionsProvider)
            .updateGrade(_course.courseId, p.courseId, grade),
        'أصبح التقدير المطلوب في ${p.code} هو $grade',
      );

  Future<void> _remove(LinkedCourse p) async {
    final confirmed = await confirmAction(
      context,
      title: 'حذف متطلب سابق',
      message: 'لن يكون النجاح في ${p.code} شرطًا لتسجيل ${_course.code}.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(
      () => ref
          .read(prerequisiteActionsProvider)
          .remove(_course.courseId, p.courseId),
      'تم حذف ${p.code} من متطلبات ${_course.code}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final course = _course;
    final grades = ref.watch(passingGradesProvider).value ?? const <String>[];

    final isManager = ref.watch(userRoleProvider).value == UserRole.systemManager;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: CourseHeading(
                  code: course.code, title: course.title, large: true),
            ),
            if (isManager)
              TextButton.icon(
                onPressed: _busy ? null : _editCourse,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('تعديل المادة'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          [
            creditsLabel(course.credits),
            if (course.phase != null) phaseLabel(course.phase!),
            if (course.requirement != null)
              course.requirement == 'elective' ? 'اختيارية' : 'إجبارية',
          ].join(' · '),
          style: muted,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child:
                  Text('المتطلبات السابقة', style: theme.textTheme.titleSmall),
            ),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _add,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Icon(Icons.add),
              label: const Text('إضافة متطلب'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (course.prerequisites.isEmpty)
          Text('لا توجد متطلبات سابقة', style: muted)
        else
          for (final p in course.prerequisites)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: CourseHeading(code: p.code, title: p.title)),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'أقل تقدير مطلوب',
                    child: DropdownButton<String>(
                      key: Key('grade-${p.courseId}'),
                      value: p.minGrade,
                      onChanged: _busy
                          ? null
                          : (grade) {
                              if (grade != null && grade != p.minGrade) {
                                _updateGrade(p, grade);
                              }
                            },
                      items: [
                        // التقدير الحالي يفضل ظاهر حتى لو قائمة التقديرات لسه بتحمّل
                        for (final g in {...grades, ?p.minGrade})
                          DropdownMenuItem(value: g, child: Text(g)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف المتطلب',
                    color: theme.colorScheme.error,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _busy ? null : () => _remove(p),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 20),
        Text('مواد تعتمد على هذه المادة', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (course.unlocks.isEmpty)
          Text('لا توجد مواد تعتمد عليها', style: muted)
        else
          for (final u in course.unlocks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CourseHeading(code: u.code, title: u.title),
            ),
      ],
    );
  }
}
