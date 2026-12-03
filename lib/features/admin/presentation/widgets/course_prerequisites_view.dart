import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../manager/presentation/widgets/course_form_dialog.dart';
import '../../../manager/providers/catalog_providers.dart';
import '../../data/prerequisite_models.dart';
import '../../providers/admin_providers.dart';
import 'add_prerequisite_dialog.dart';
import '../../../../core/l10n/l10n.dart';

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
  Map<String, String> get _messages => {
    'not_found': context.l10n.thisPrerequisiteNoLongerExists,
  };

  CoursePrerequisites get _course => widget.course;

  Future<void> _run(
    Future<String> Function() action,
    String successMessage,
  ) async {
    setState(() => _busy = true);
    await runRegistrationAction(
      context,
      action: action,
      successMessage: successMessage,
      messages: _messages,
    );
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
          .add(
            _course.courseId,
            picked.course.courseId,
            picked.minGrade,
            programId: _course.programId,
          ),
      context.l10n.wasAddedAsAPrerequisite(picked.course.code, _course.code),
    );
  }

  Future<void> _updateGrade(LinkedCourse p, String grade) => _run(
    () => ref
        .read(prerequisiteActionsProvider)
        .updateGrade(
          _course.courseId,
          p.courseId,
          grade,
          programId: _course.programId,
        ),
    context.l10n.theRequiredGradeInIs(p.code, grade),
  );

  Future<void> _remove(LinkedCourse p) async {
    final confirmed = await confirmAction(
      context,
      title: context.l10n.deletePrerequisite,
      message: context.l10n.passingWillNoLongerBe(p.code, _course.code),
      confirmLabel: context.l10n.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(
      () => ref
          .read(prerequisiteActionsProvider)
          .remove(_course.courseId, p.courseId, programId: _course.programId),
      context.l10n.wasRemovedFromThePrerequisites(p.code, _course.code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final course = _course;
    final grades = ref.watch(passingGradesProvider).value ?? const <String>[];

    final isManager =
        ref.watch(userRoleProvider).value?.canEditCatalog ?? false;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: CourseHeading(
                code: course.code,
                title: course.title,
                large: true,
              ),
            ),
            if (isManager)
              TextButton.icon(
                onPressed: _busy ? null : _editCourse,
                icon: const Icon(Icons.edit_outlined),
                label: Text(context.l10n.editCourse),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          [
            creditsLabel(course.credits),
            if (course.phase != null) phaseLabel(course.phase!),
            if (course.requirement != null)
              course.requirement == 'elective'
                  ? context.l10n.elective
                  : context.l10n.compulsory,
          ].join(' · '),
          style: muted,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.prerequisites2,
                style: theme.textTheme.titleSmall,
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _add,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(Icons.add),
              label: Text(context.l10n.addPrerequisite),
            ),
          ],
        ),
        // نفس المادة متطلباتها ممكن تختلف من برنامج للتاني في نفس اللائحة
        if (course.programCode != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              context.l10n.prerequisitesOfProgram(course.programCode!),
              key: const Key('prerequisites-program'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (course.prerequisites.isEmpty)
          Text(context.l10n.noPrerequisites2, style: muted)
        else
          for (final p in course.prerequisites)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: CourseHeading(code: p.code, title: p.title),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: context.l10n.minimumRequiredGrade,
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
                    tooltip: context.l10n.deletePrerequisite2,
                    color: theme.colorScheme.error,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _busy ? null : () => _remove(p),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 20),
        Text(
          context.l10n.coursesThatDependOnThis,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        if (course.unlocks.isEmpty)
          Text(context.l10n.noCoursesDependOnIt, style: muted)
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
