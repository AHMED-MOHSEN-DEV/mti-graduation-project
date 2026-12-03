import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../courses/presentation/widgets/meetings_list.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../data/teaching_models.dart';
import '../../providers/teaching_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// معانى أكواد الرفض في رصد الدرجات (نفس الكود ممكن يتفسر غير كده في شاشات تانية).
Map<String, String> get _messages => {
  'not_found': tr.theStudentIsntRegisteredIn,
  'invalid_grade': tr.thisGradeCantBeRecorded,
};

/// كشف طلاب شعبة ورصد درجاتهم. كل تقدير بيتحفظ لحظة اختياره ويوصل للطالب كإشعار.
/// بيتعرض جنب القائمة على الديسكتوب، وكصفحة على الموبايل.
class SectionRosterView extends ConsumerStatefulWidget {
  const SectionRosterView({super.key, required this.section});

  final TeachingSection section;

  @override
  ConsumerState<SectionRosterView> createState() => _SectionRosterViewState();
}

class _SectionRosterViewState extends ConsumerState<SectionRosterView> {
  /// الطلاب اللي درجتهم لسه بتتحفظ.
  final _saving = <String>{};

  Future<void> _setGrade(RosterStudent student, String? grade) async {
    if (grade == student.grade) return;
    setState(() => _saving.add(student.studentId));
    await runRegistrationAction(
      context,
      messages: _messages,
      action: () => ref
          .read(teachingActionsProvider)
          .setGrade(widget.section.sectionId, student.studentId, grade),
      successMessage: grade == null
          ? context.l10n.theGradeOfWasCleared(student.universityCode)
          : context.l10n.recordedFor(grade, student.universityCode),
    );
    if (mounted) setState(() => _saving.remove(student.studentId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final section = widget.section;
    final roster = rosterProvider(section.sectionId);
    final query = ref.watch(rosterSearchProvider);
    final letters = ref.watch(gradeLettersProvider).value ?? const <String>[];

    return AsyncValueView<List<RosterStudent>>(
      value: ref.watch(roster),
      onRetry: () => ref.invalidate(roster),
      loading: const SkeletonList(itemHeight: 64),
      data: (students) {
        final graded = students.where((s) => s.grade != null).length;
        final shown = [
          for (final s in students)
            if (s.matches(query)) s,
        ];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CourseHeading(
              code: section.code,
              title: section.title,
              large: true,
            ),
            const SizedBox(height: 4),
            Text(
              [
                context.l10n.section2(section.sectionNo),
                creditsLabel(section.credits),
                section.semesterLabel,
              ].join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            MeetingsList(section.meetings),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.registeredStudents(students.length),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  students.isEmpty
                      ? ''
                      : context.l10n.ofRecorded(graded, students.length),
                  key: const Key('graded-count'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (students.isNotEmpty) ...[
              const SizedBox(height: 6),
              ClipRect(
                child: LinearProgressIndicator(
                  value: graded / students.length,
                  minHeight: 6,
                  color: UiStatus.approved.color(context),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: ref.read(rosterSearchProvider.notifier).set,
                decoration: InputDecoration(
                  hintText: context.l10n.searchByUniversityCodeOr,
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (students.isEmpty)
              SizedBox(
                height: 240,
                child: EmptyView(
                  icon: Icons.group_off_outlined,
                  title: context.l10n.noRegisteredStudents,
                  message: context.l10n.studentsAppearHereAfterTheir,
                ),
              )
            else if (shown.isEmpty)
              SizedBox(
                height: 200,
                child: EmptyView(
                  icon: Icons.search_off,
                  title: context.l10n.noResults,
                ),
              )
            else
              for (final s in shown)
                _StudentRow(
                  student: s,
                  letters: letters,
                  saving: _saving.contains(s.studentId),
                  onGrade: (grade) => _setGrade(s, grade),
                ),
          ],
        );
      },
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.letters,
    required this.saving,
    required this.onGrade,
  });

  final RosterStudent student;
  final List<String> letters;
  final bool saving;
  final void Function(String? grade) onGrade;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final grade = student.grade;
    // التقدير الحالي لازم يفضل في القايمة حتى لو القايمة لسه بتحمّل
    final options = {...letters, ?grade}.toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.universityCode,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontFamily: AppTheme.monoFontFamily,
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(student.fullName, style: theme.textTheme.titleSmall),
                  if (student.isImprovement)
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TagBadge(context.l10n.improvement),
                      ),
                    ),
                ],
              ),
            ),
            if (saving)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            else
              DropdownButton<String?>(
                key: Key('grade-${student.universityCode}'),
                value: grade,
                hint: Text(context.l10n.notRecorded),
                underline: const SizedBox.shrink(),
                onChanged: onGrade,
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(context.l10n.noGrade),
                  ),
                  for (final g in options)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
