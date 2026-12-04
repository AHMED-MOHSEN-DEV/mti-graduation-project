import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../coordination/data/coordination_models.dart';
import '../../../core/layout/breakpoints.dart';
import '../../coordination/presentation/widgets/program_timetable_view.dart';
import '../../coordination/presentation/widgets/sections_scope.dart';
import '../../manager/presentation/widgets/departments_dialog.dart';
import '../../coordination/presentation/widgets/staff_sections_view.dart';
import '../data/semester_models.dart';
import '../providers/operations_providers.dart';
import '../../../core/files/spreadsheet.dart';
import '../../manager/data/import_file.dart';
import '../../manager/presentation/widgets/import_dialog.dart';
import 'widgets/course_equivalents_dialog.dart';
import 'widgets/meeting_edit_dialog.dart';
import 'widgets/section_form_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// إدارة الشعب: الفصل، ثم القسم (التخصص الرئيسي) ثم البرنامج (الفرعي) والسنة والترم، والشعب كقائمة أو جدول أسبوعي.
/// الضغط على شعبة بيعدّلها، وعلى ميعاد في الجدول بيعدّل الميعاد ده.
class SectionsAdminScreen extends ConsumerWidget {
  const SectionsAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semesters =
        ref.watch(semesterRowsProvider).value ?? const <SemesterRow>[];
    final chosen = ref.watch(sectionsSemesterProvider);
    final current = semesters.where((s) => s.isCurrent).firstOrNull;
    final selected = semesters
        .where((s) => s.id == (chosen ?? current?.id))
        .firstOrNull;

    final void Function(StaffSection)? edit = selected == null
        ? null
        : (s) => showSectionFormDialog(
            context,
            semesterId: selected.id,
            section: s,
          );
    return SectionsOrTimetable(
      semesterId: selected?.id,
      onTap: edit,
      // في الجدول: الضغط على ميعاد بيعدّله هو (المادة واليوم والوقت والقاعة)
      onMeetingTap: selected == null
          ? null
          : (section, meeting, shared) => showMeetingEditDialog(
              context,
              semesterId: selected.id,
              section: section,
              meeting: meeting,
              shared: shared,
            ),
      list: (header) => StaffSectionsView(
        semesterId: selected?.id,
        onTap: edit,
        header: header,
      ),
      header: _Header(selected: selected, semesters: semesters),
    );
  }
}

/// الفصل وزرار القائمة/الجدول والإجراءات (على الموبايل في قائمة ⋮)، وتحتهم القسم والبرنامج.
class _Header extends ConsumerWidget {
  const _Header({required this.selected, required this.semesters});

  final SemesterRow? selected;
  final List<SemesterRow> semesters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = this.selected;
    final mobile = context.isMobile;

    void newSection() =>
        showSectionFormDialog(context, semesterId: selected!.id);
    void importTimetable() => showImportDialog(
      context,
      timetableImportJob(
        selected!.id,
        '${termLabel(selected.term)} ${selected.academicYear}',
      ),
    );
    void equivalents() => showCourseEquivalentsDialog(context);

    final semester = DropdownButtonFormField<int>(
      key: const Key('sections-semester'),
      initialValue: selected?.id,
      isExpanded: true,
      decoration: InputDecoration(labelText: l10n.semester, isDense: true),
      onChanged: (id) => ref.read(sectionsSemesterProvider.notifier).set(id),
      items: [
        for (final s in semesters)
          DropdownMenuItem(
            value: s.id,
            child: Text(
              '${termLabel(s.term)} ${s.academicYear}${s.isCurrent ? l10n.current : ''}',
            ),
          ),
      ],
    );

    final Widget actions = mobile
        ? PopupMenuButton<VoidCallback>(
            key: const Key('sections-actions'),
            tooltip: l10n.sectionsActions,
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              PopupMenuItem(
                key: const Key('new-section'),
                enabled: selected != null,
                value: newSection,
                child: ListTile(
                  leading: const Icon(Icons.add),
                  title: Text(l10n.newSection),
                ),
              ),
              PopupMenuItem(
                key: const Key('import-timetable'),
                enabled: selected != null,
                value: importTimetable,
                child: ListTile(
                  leading: const Icon(Icons.upload_file),
                  title: Text(l10n.importTimetableButton),
                ),
              ),
              PopupMenuItem(
                key: const Key('course-equivalents'),
                value: equivalents,
                child: ListTile(
                  leading: const Icon(Icons.link),
                  title: Text(l10n.courseEquivalentsButton),
                ),
              ),
            ],
          )
        : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: const Key('new-section'),
                style: AppTheme.primaryAction(context),
                onPressed: selected == null ? null : newSection,
                icon: const Icon(Icons.add),
                label: Text(l10n.newSection),
              ),
              OutlinedButton.icon(
                key: const Key('import-timetable'),
                onPressed: selected == null ? null : importTimetable,
                icon: const Icon(Icons.upload_file),
                label: Text(l10n.importTimetableButton),
              ),
              OutlinedButton.icon(
                key: const Key('course-equivalents'),
                onPressed: equivalents,
                icon: const Icon(Icons.link),
                label: Text(l10n.courseEquivalentsButton),
              ),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: mobile
              ? Row(
                  children: [
                    Expanded(child: semester),
                    const SizedBox(width: 8),
                    const SectionsModeToggle(),
                    actions,
                  ],
                )
              : Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(width: 260, child: semester),
                    const SectionsModeToggle(),
                    actions,
                  ],
                ),
        ),
        SectionsScopeBar(
          onManageDepartments: () => showDepartmentsDialog(context),
        ),
      ],
    );
  }
}

/// رفع جدول المحاضرات والسكاشن (Excel) على الفصل [semesterId].
ImportJob timetableImportJob(int semesterId, String semesterLabel) => ImportJob(
  title: timetableSpec.title,
  help: timetableSpec.help,
  unit: timetableSpec.unit,
  extensions: spreadsheetExtensions,
  spec: timetableSpec,
  context: tr.importTimetableSemester(semesterLabel),
  toggleLabel: tr.skipUnknownCourses,
  toggleFixes: const {'course_not_found', 'program_not_found'},
  run: (ref, payload, {required dryRun, toggle = false}) => ref
      .read(operationsActionsProvider)
      .importTimetable(
        semesterId,
        payload as List<Map<String, String>>,
        dryRun: dryRun,
        skipUnknown: toggle,
      ),
);
