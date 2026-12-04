import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../coordination/data/coordination_models.dart';
import '../../coordination/presentation/widgets/program_timetable_view.dart';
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

/// إدارة الشعب: اختيار الفصل، وإضافة شعبة، وتعديل سعتها ومدرسها ومواعيدها بالضغط عليها.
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
          : (section, meeting) => showMeetingEditDialog(
              context,
              semesterId: selected.id,
              section: section,
              meeting: meeting,
            ),
      list: (header) => StaffSectionsView(
        semesterId: selected?.id,
        onTap: edit,
        header: header,
      ),
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<int>(
                key: const Key('sections-semester'),
                initialValue: selected?.id,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.l10n.semester,
                  isDense: true,
                ),
                onChanged: (id) =>
                    ref.read(sectionsSemesterProvider.notifier).set(id),
                items: [
                  for (final s in semesters)
                    DropdownMenuItem(
                      value: s.id,
                      child: Text(
                        '${termLabel(s.term)} ${s.academicYear}${s.isCurrent ? context.l10n.current : ''}',
                      ),
                    ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('new-section'),
              style: AppTheme.primaryAction(context),
              onPressed: selected == null
                  ? null
                  : () =>
                        showSectionFormDialog(context, semesterId: selected.id),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.newSection),
            ),
            OutlinedButton.icon(
              key: const Key('import-timetable'),
              onPressed: selected == null
                  ? null
                  : () => showImportDialog(
                      context,
                      timetableImportJob(
                        selected.id,
                        '${termLabel(selected.term)} ${selected.academicYear}',
                      ),
                    ),
              icon: const Icon(Icons.upload_file),
              label: Text(context.l10n.importTimetableButton),
            ),
            OutlinedButton.icon(
              key: const Key('course-equivalents'),
              onPressed: () => showCourseEquivalentsDialog(context),
              icon: const Icon(Icons.link),
              label: Text(context.l10n.courseEquivalentsButton),
            ),
          ],
        ),
      ),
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
