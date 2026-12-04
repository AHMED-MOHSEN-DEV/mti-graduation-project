import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/period_timetable.dart';
import '../../../admin/data/prerequisite_models.dart';
import '../../../admin/providers/admin_providers.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../courses/data/offered_section.dart';
import '../../../courses/providers/courses_providers.dart';
import '../../data/coordination_models.dart';
import '../../providers/coordination_providers.dart';

/// البرنامج والسنة والترم المختارين في الجدول الأسبوعي.
final timetableProgramProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);
final timetableYearProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);
final timetableTermProvider = NotifierProvider<ValueController<int?>, int?>(
  () => ValueController(null),
);

/// ميعاد واحد في الجدول: الشعبة ومكان مادتها في خطة البرنامج.
class TimetableSlot {
  const TimetableSlot({
    required this.section,
    required this.meeting,
    this.planYear,
    this.planTerm,
  });

  final StaffSection section;
  final Meeting meeting;
  final int? planYear;
  final int? planTerm;

  int get startMinutes => _minutes(meeting.start);
  int get endMinutes => _minutes(meeting.end);

  static int _minutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  bool overlaps(TimetableSlot o) =>
      meeting.day == o.meeting.day &&
      startMinutes < o.endMinutes &&
      o.startMinutes < endMinutes;
}

/// مواعيد شعب مواد البرنامج، مع التعارضات بين مواد نفس السنة والترم.
/// الطالب في سنة معينة بياخد مواد ترمه مع بعض، فميعادين متداخلين لمادتين مختلفتين = مشكلة.
/// (شعبتين لنفس المادة متداخلين عادي: الطالب بياخد واحدة بس.)
({
  List<TimetableSlot> slots,
  Map<TimetableSlot, Set<String>> conflicts,
  List<StaffSection> noMeetings,
})
buildTimetable(
  List<StaffSection> sections,
  List<CoursePrerequisites> plan, {
  int? year,
  int? term,
}) {
  final placement = {for (final c in plan) c.courseId: c};
  final slots = <TimetableSlot>[];
  final noMeetings = <StaffSection>[];
  for (final s in sections) {
    final course = placement[s.courseId];
    if (course == null) continue;
    if (year != null && course.planYear != year) continue;
    if (term != null && course.planTerm != term) continue;
    if (s.meetings.isEmpty) noMeetings.add(s);
    for (final m in s.meetings) {
      slots.add(
        TimetableSlot(
          section: s,
          meeting: m,
          planYear: course.planYear,
          planTerm: course.planTerm,
        ),
      );
    }
  }
  final conflicts = <TimetableSlot, Set<String>>{};
  for (var i = 0; i < slots.length; i++) {
    for (var j = i + 1; j < slots.length; j++) {
      final a = slots[i], b = slots[j];
      if (a.section.courseId == b.section.courseId) continue;
      if (a.planYear == null ||
          a.planYear != b.planYear ||
          a.planTerm != b.planTerm) {
        continue;
      }
      if (!a.overlaps(b)) continue;
      conflicts.putIfAbsent(a, () => {}).add(b.section.code);
      conflicts.putIfAbsent(b, () => {}).add(a.section.code);
    }
  }
  return (slots: slots, conflicts: conflicts, noMeetings: noMeetings);
}

/// مواعيد مجموعة واحدة (زي "Electrical Phase 1-A") بشكل جدول الكلية، والتداخل بين موادها.
({
  List<TimetableSlot> slots,
  Map<TimetableSlot, Set<String>> conflicts,
  List<StaffSection> noMeetings,
})
groupTimetable(List<StaffSection> sections, String group) {
  final slots = <TimetableSlot>[];
  final noMeetings = <StaffSection>[];
  for (final s in sections) {
    // الشعب المربوطة (معادلة المواد) نسخة من أصلها، وبتظهر سطر تحت الأصل
    if (s.groupName != group || s.isLinked) continue;
    if (s.meetings.isEmpty) noMeetings.add(s);
    for (final m in s.meetings) {
      slots.add(TimetableSlot(section: s, meeting: m));
    }
  }
  final conflicts = <TimetableSlot, Set<String>>{};
  for (var i = 0; i < slots.length; i++) {
    for (var j = i + 1; j < slots.length; j++) {
      final a = slots[i], b = slots[j];
      if (a.section.courseId == b.section.courseId || !a.overlaps(b)) continue;
      conflicts.putIfAbsent(a, () => {}).add(b.section.code);
      conflicts.putIfAbsent(b, () => {}).add(a.section.code);
    }
  }
  return (slots: slots, conflicts: conflicts, noMeetings: noMeetings);
}

/// أسماء المجموعات في الشعب، بالترتيب.
List<String> timetableGroups(List<StaffSection> sections) =>
    {for (final s in sections) ?s.groupName}.toList()..sort();

/// طريقة العرض: true = حسب المجموعة، false = حسب البرنامج والسنة، null = تلقائي
/// (المجموعة لو الشعب جاية من رفع جدول الكلية).
final timetableByGroupProvider =
    NotifierProvider<ValueController<bool?>, bool?>(
      () => ValueController(null),
    );
final timetableGroupProvider =
    NotifierProvider<ValueController<String?>, String?>(
      () => ValueController(null),
    );

/// الجدول الأسبوعي بشكل جداول الكلية (الأيام صفوف والفترات أعمدة): لمجموعة، أو لبرنامج بالسنة والترم.
/// على الموبايل الأيام في tabs.
class ProgramTimetableView extends ConsumerWidget {
  const ProgramTimetableView({
    super.key,
    this.semesterId,
    this.header,
    this.onTap,
    this.onMeetingTap,
  });

  /// null = الفصل الحالي.
  final int? semesterId;
  final Widget? header;

  /// الأدمن: تعديل الشعبة. المنسق: تفاصيلها.
  final void Function(StaffSection section)? onTap;

  /// الأدمن: تعديل الميعاد اللي اتداس عليه (بيغلب [onTap] في الجدول).
  final void Function(StaffSection section, Meeting meeting)? onMeetingTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programs =
        ref.watch(accountScopeProvider).value?.programs ?? const [];
    final chosen = ref.watch(timetableProgramProvider);
    final programId =
        chosen ?? (programs.length == 1 ? programs.single.id : null);
    final year = ref.watch(timetableYearProvider);
    final term = ref.watch(timetableTermProvider);
    final byGroupChoice = ref.watch(timetableByGroupProvider);
    final groupChoice = ref.watch(timetableGroupProvider);
    final sectionsProvider = staffSectionsProvider(semesterId);
    final sections = ref.watch(sectionsProvider);
    final planProvider = programId == null
        ? null
        : programPrerequisiteMapProvider(programId);
    final plan = planProvider == null ? null : ref.watch(planProvider);

    final body = AsyncValueView<List<StaffSection>>(
      value: sections,
      onRetry: () => ref.invalidate(sectionsProvider),
      loading: const SkeletonList(itemHeight: 90),
      data: (sections) {
        final groups = timetableGroups(sections);
        final byGroup = byGroupChoice ?? groups.isNotEmpty;
        final group = groups.contains(groupChoice)
            ? groupChoice
            : (groups.isEmpty ? null : groups.first);

        final filters = Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<bool>(
                key: const Key('timetable-mode'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(context.l10n.timetableByGroup),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(context.l10n.timetableByProgram),
                  ),
                ],
                selected: {byGroup},
                onSelectionChanged: (v) =>
                    ref.read(timetableByGroupProvider.notifier).set(v.first),
              ),
              if (byGroup && groups.isNotEmpty)
                DropdownMenu<String>(
                  key: const Key('timetable-group'),
                  initialSelection: group,
                  label: Text(context.l10n.timetableGroupLabel),
                  width: context.isMobile ? 260 : 320,
                  enableFilter: true,
                  requestFocusOnTap: !context.isMobile,
                  dropdownMenuEntries: [
                    for (final g in groups)
                      DropdownMenuEntry(value: g, label: g),
                  ],
                  onSelected: (g) =>
                      ref.read(timetableGroupProvider.notifier).set(g),
                ),
              if (!byGroup) ...[
                DropdownMenu<int>(
                  key: const Key('timetable-program'),
                  initialSelection: programId,
                  label: Text(context.l10n.program),
                  width: context.isMobile ? 240 : 300,
                  dropdownMenuEntries: [
                    for (final p in programs)
                      DropdownMenuEntry(
                        value: p.id,
                        label: '${p.code} · ${p.name}',
                      ),
                  ],
                  onSelected: (id) =>
                      ref.read(timetableProgramProvider.notifier).set(id),
                ),
                DropdownMenu<int?>(
                  key: const Key('timetable-year'),
                  initialSelection: year,
                  label: Text(context.l10n.allYears),
                  width: 190,
                  dropdownMenuEntries: [
                    DropdownMenuEntry(
                      value: null,
                      label: context.l10n.allYears,
                    ),
                    for (final y in const [0, 1, 2, 3, 4])
                      DropdownMenuEntry(value: y, label: planYearLabel(y)),
                  ],
                  onSelected: (y) =>
                      ref.read(timetableYearProvider.notifier).set(y),
                ),
                SegmentedButton<int?>(
                  key: const Key('timetable-term'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: null,
                      label: Text(context.l10n.allTerms),
                    ),
                    ButtonSegment(value: 1, label: Text(planTermLabel(1))),
                    ButtonSegment(value: 2, label: Text(planTermLabel(2))),
                  ],
                  selected: {term},
                  onSelectionChanged: (v) =>
                      ref.read(timetableTermProvider.notifier).set(v.first),
                ),
              ],
            ],
          ),
        );

        Widget content;
        if (byGroup) {
          content = group == null
              ? EmptyView(
                  icon: Icons.calendar_view_week_outlined,
                  title: context.l10n.timetableNoGroups,
                )
              : _timetable(
                  context,
                  groupTimetable(sections, group),
                  title: group,
                  conflictsText: context.l10n.timetableGroupConflicts,
                );
        } else if (programId == null || plan == null) {
          content = EmptyView(
            icon: Icons.calendar_view_week_outlined,
            title: context.l10n.chooseProgramForTimetable,
          );
        } else {
          content = AsyncValueView<List<CoursePrerequisites>>(
            value: plan,
            onRetry: () => ref.invalidate(planProvider!),
            loading: const SkeletonList(itemHeight: 90),
            data: (plan) {
              final t = buildTimetable(sections, plan, year: year, term: term);
              if (t.slots.isEmpty && t.noMeetings.isEmpty) {
                return EmptyView(
                  icon: Icons.event_busy_outlined,
                  title: context.l10n.timetableEmpty,
                );
              }
              return _timetable(
                context,
                t,
                showGroup: true,
                conflictsText: context.l10n.timetableConflicts,
              );
            },
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            filters,
            Expanded(child: content),
          ],
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        Expanded(child: body),
      ],
    );
  }

  Widget _timetable(
    BuildContext context,
    ({
      List<TimetableSlot> slots,
      Map<TimetableSlot, Set<String>> conflicts,
      List<StaffSection> noMeetings,
    })
    t, {
    String? title,
    bool showGroup = false,
    required String Function(int count) conflictsText,
  }) {
    final theme = Theme.of(context);
    final entries = [
      for (final s in t.slots)
        TimetableEntry(
          key: Key(
            'slot-${s.section.sectionId}-${s.meeting.day}-${s.meeting.start}',
          ),
          day: s.meeting.day,
          start: s.meeting.start,
          end: s.meeting.end,
          kind: s.meeting.kind,
          code: s.section.code,
          title: s.section.title,
          room: s.meeting.room,
          staff: s.meeting.staff ?? s.section.instructorName,
          group: showGroup ? s.section.groupName : null,
          linked: s.section.linkedCodes.isEmpty
              ? null
              : (s.section.isLinked
                    ? context.l10n.taughtWithCode(s.section.linkedCodes.first)
                    : context.l10n.alsoTaughtTo(
                        s.section.linkedCodes.join('، '),
                      )),
          clashes: t.conflicts[s] ?? const {},
          onTap: onMeetingTap != null
              ? () => onMeetingTap!(s.section, s.meeting)
              : (onTap == null ? null : () => onTap!(s.section)),
        ),
    ];
    return PeriodTimetable(
      entries: entries,
      title: title,
      header: [
        if (t.conflicts.isNotEmpty)
          _Notice(
            key: const Key('timetable-conflicts'),
            status: UiStatus.rejected,
            text: conflictsText(t.conflicts.length),
          ),
        if (t.noMeetings.isNotEmpty)
          _Notice(
            status: UiStatus.warning,
            text: context.l10n.sectionsWithoutMeetings(
              t.noMeetings.map((s) => '${s.code}/${s.sectionNo}').join('، '),
            ),
          ),
        if ((onTap != null || onMeetingTap != null) && entries.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              context.l10n.timetableEditHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.status, required this.text});

  final UiStatus status;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = status.color(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: Brand.tint(color),
      child: Row(
        children: [
          Icon(status.icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// شاشة الشعب: قائمة، أو الجدول الأسبوعي لبرنامج.
final sectionsTimetableModeProvider =
    NotifierProvider<ValueController<bool>, bool>(() => ValueController(false));

/// الشعب كقائمة ([StaffSectionsView]) أو كجدول أسبوعي ([ProgramTimetableView]) بزرار فوق.
class SectionsOrTimetable extends ConsumerWidget {
  const SectionsOrTimetable({
    super.key,
    required this.list,
    this.semesterId,
    this.header,
    this.onTap,
    this.onMeetingTap,
  });

  /// القائمة، وفوقها الهيدر اللي بيتبعت لها.
  final Widget Function(Widget header) list;
  final int? semesterId;
  final Widget? header;
  final void Function(StaffSection section)? onTap;

  /// الأدمن: تعديل الميعاد اللي اتداس عليه (بيغلب [onTap] في الجدول).
  final void Function(StaffSection section, Meeting meeting)? onMeetingTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timetable = ref.watch(sectionsTimetableModeProvider);
    final top = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SegmentedButton<bool>(
              key: const Key('sections-mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.view_list_outlined),
                  label: Text(context.l10n.sectionsListView),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.calendar_view_week_outlined),
                  label: Text(context.l10n.weeklyTimetable),
                ),
              ],
              selected: {timetable},
              onSelectionChanged: (v) =>
                  ref.read(sectionsTimetableModeProvider.notifier).set(v.first),
            ),
          ),
        ),
        ?header,
      ],
    );
    return timetable
        ? ProgramTimetableView(
            semesterId: semesterId,
            header: top,
            onTap: onTap,
            onMeetingTap: onMeetingTap,
          )
        : list(top);
  }
}
