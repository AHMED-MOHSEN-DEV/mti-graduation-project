import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';
import 'course_form_dialog.dart';
import '../../../../core/l10n/l10n.dart';

/// تعديل مكان مادة في خطة البرنامج، أو إزالتها منها. بيرجّع true لو حصل تغيير.
Future<bool> showEditPlanCourseDialog(BuildContext context,
        {required int programId, required PlanEntry entry}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => _PlacementDialog(
          programId: programId, course: entry.course, entry: entry),
    ) ??
    false;

/// إضافة مادة للخطة: بيختار من المواد الموجودة (أو ينشئ مادة جديدة) وبعدين مكانها.
Future<bool> showAddPlanCourseDialog(BuildContext context,
    {required int programId, required Set<int> inPlan}) async {
  final picked = await showDialog<CourseInfo>(
    context: context,
    builder: (context) => _PickCourseDialog(inPlan: inPlan),
  );
  if (picked == null || !context.mounted) return false;
  return await showDialog<bool>(
        context: context,
        builder: (context) =>
            _PlacementDialog(programId: programId, course: picked),
      ) ??
      false;
}

class _PickCourseDialog extends ConsumerStatefulWidget {
  const _PickCourseDialog({required this.inPlan});

  final Set<int> inPlan;

  @override
  ConsumerState<_PickCourseDialog> createState() => _PickCourseDialogState();
}

class _PickCourseDialogState extends ConsumerState<_PickCourseDialog> {
  String _query = '';

  /// بعد إنشاء مادة جديدة بتتختار على طول عشان نحدد مكانها.
  Future<void> _createCourse() async {
    int? createdId;
    final navigator = Navigator.of(context);
    await showCourseFormDialog(context, onSaved: (id) => createdId = id);
    if (createdId == null) return;
    final courses = await ref.read(catalogCoursesProvider.future);
    final created = courses.where((c) => c.id == createdId).firstOrNull;
    if (created != null) navigator.pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final provider = catalogCoursesProvider;

    return AlertDialog(
      title: Text(context.l10n.addACourseToThe),
      contentPadding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
      content: SizedBox(
        width: 460,
        height: 460,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: context.l10n.searchByCourseCodeOr,
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: AsyncValueView<List<CourseInfo>>(
                value: ref.watch(provider),
                onRetry: () => ref.invalidate(provider),
                loading: const SkeletonList(itemHeight: 48),
                data: (courses) {
                  final shown = [
                    for (final c in courses)
                      if (!widget.inPlan.contains(c.id) && c.matches(_query)) c,
                  ];
                  if (shown.isEmpty) {
                    return EmptyView(
                        icon: Icons.search_off,
                        title: context.l10n.noCourses,
                        message: context.l10n.allMatchingCoursesAreAlready);
                  }
                  return ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final c = shown[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                        title: CourseHeading(code: c.code, title: c.title),
                        trailing: Text(creditsLabel(c.credits),
                            style: Theme.of(context).textTheme.labelSmall),
                        onTap: () => Navigator.of(context).pop(c),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: _createCourse,
          icon: const Icon(Icons.add),
          label: Text(context.l10n.newCourse),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}

/// مكان المادة في الخطة: مرحلة، إجباري/اختياري، مجموعة، سنة وترم.
class _PlacementDialog extends ConsumerStatefulWidget {
  const _PlacementDialog({
    required this.programId,
    required this.course,
    this.entry,
  });

  final int programId;
  final CourseInfo course;

  /// null = إضافة جديدة للخطة.
  final PlanEntry? entry;

  @override
  ConsumerState<_PlacementDialog> createState() => _PlacementDialogState();
}

class _PlacementDialogState extends ConsumerState<_PlacementDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _phase = widget.entry?.phase ?? 'preparatory';
  late String _requirement = widget.entry?.requirement ?? 'compulsory';
  late int? _groupId = widget.entry?.groupId;
  late int? _year = widget.entry?.planYear;
  late int? _term = widget.entry?.planTerm;

  bool get _editing => widget.entry != null;

  Future<String> _save() => ref.read(catalogActionsProvider).setPlanCourse(
        programId: widget.programId,
        courseId: widget.course.id,
        phase: _phase,
        requirement: _requirement,
        groupId: _requirement == 'elective' ? _groupId : null,
        year: _year,
        term: _year == null ? null : (_term ?? 1),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = ref.watch(programGroupsProvider(widget.programId)).value ??
        const <ElectiveGroup>[];

    return FormDialogFrame(
      title: _editing ? context.l10n.coursePlacementInThePlan : context.l10n.add2(widget.course.code),
      formKey: _formKey,
      onSubmit: _save,
      onDelete: _editing
          ? () => ref
              .read(catalogActionsProvider)
              .removePlanCourse(widget.programId, widget.course.id)
          : null,
      deleteTitle: context.l10n.removeFromThePlan,
      deleteMessage: context.l10n.willBeRemovedFromThe(widget.course.code),
      extraActions: [
        if (_editing)
          TextButton.icon(
            onPressed: () => showCourseFormDialog(context, course: widget.course),
            icon: const Icon(Icons.edit_outlined),
            label: Text(context.l10n.courseDetails2),
          ),
      ],
      children: [
        CourseHeading(code: widget.course.code, title: widget.course.title),
        const SizedBox(height: 4),
        Text(
          creditsLabel(widget.course.credits),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int?>(
          key: const Key('plan-year'),
          initialValue: _year,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.year),
          onChanged: (y) => setState(() => _year = y),
          items: [
            DropdownMenuItem(value: null, child: Text(context.l10n.noSpecificTerm)),
            for (var y = 0; y <= 4; y++)
              DropdownMenuItem(value: y, child: Text(planYearLabel(y))),
          ],
        ),
        if (_year != null) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: const Key('plan-term'),
            initialValue: _term ?? 1,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.term),
            onChanged: (t) => setState(() => _term = t),
            items: [
              for (final t in const [1, 2])
                DropdownMenuItem(value: t, child: Text(planTermLabel(t))),
            ],
          ),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: const Key('plan-phase'),
          initialValue: _phase,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.phase),
          onChanged: (p) => setState(() => _phase = p ?? _phase),
          items: [
            for (final p in const ['preparatory', 'basic', 'specialized'])
              DropdownMenuItem(value: p, child: Text(phaseLabel(p))),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: const Key('plan-requirement'),
          initialValue: _requirement,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.type),
          onChanged: (r) => setState(() => _requirement = r ?? _requirement),
          items: [
            DropdownMenuItem(value: 'compulsory', child: Text(context.l10n.compulsory)),
            DropdownMenuItem(value: 'elective', child: Text(context.l10n.elective)),
          ],
        ),
        if (_requirement == 'elective') ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: const Key('plan-group'),
            initialValue: groups.any((g) => g.id == _groupId) ? _groupId : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: context.l10n.electiveGroup,
              helperText: groups.isEmpty
                  ? context.l10n.thereAreNoGroupsCreate
                  : null,
            ),
            onChanged: (g) => setState(() => _groupId = g),
            validator: (v) => v == null ? context.l10n.chooseTheGroup : null,
            items: [
              for (final g in groups)
                DropdownMenuItem(value: g.id, child: Text('${g.code} · ${g.name}')),
            ],
          ),
        ],
      ],
    );
  }
}
