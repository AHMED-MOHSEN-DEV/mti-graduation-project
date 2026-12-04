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
import '../../../courses/data/offered_section.dart';
import '../../../courses/providers/courses_providers.dart';
import '../../data/coordination_models.dart';
import '../../providers/coordination_providers.dart';
import 'sections_scope.dart';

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
/// الطالب في سنة معينة بياخد مواد ترمه مع بعض، فميعادين متداخلين لمادتين مختلفتين = مشكلة،
/// بس جوه نفس المجموعة (لو الشعب جاية من جدول الكلية بمجموعات).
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
      // كل مجموعة طلابها بيحضروا مواعيدها هي بس: ميعادين في مجموعتين مختلفتين مش تعارض
      // (والمحاضرة المشتركة بين 1-C و2-C و3-C بتتكرر في كل مجموعة بنفس الميعاد)
      final ga = a.section.groupName, gb = b.section.groupName;
      if (ga != null && gb != null && ga != gb) continue;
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

/// المحاضرة المشتركة: الدكتور بيدي محاضرة واحدة بتحضرها كذا مجموعة (1-D و2-D و3-D)، وهي في الجدول
/// ميعاد متكرر في شعبة كل مجموعة. بتتجمع في خانة واحدة: نفس المادة واليوم والوقت والقاعة والنوع.
List<List<TimetableSlot>> sharedMeetings(List<TimetableSlot> slots) {
  final byKey = <String, List<TimetableSlot>>{};
  for (final s in slots) {
    final m = s.meeting;
    byKey
        .putIfAbsent(
          '${s.section.courseId}|${m.day}|${m.start}|${m.end}|${m.room}|${m.kind}',
          () => [],
        )
        .add(s);
  }
  return byKey.values.toList();
}

/// نسخ المحاضرة المشتركة في شعب المجموعات التانية: نفس المادة والميعاد والقاعة والنوع، عشان تعديلها يتطبق على كلهم.
List<StaffSection> sharedCopies(
  List<StaffSection> all,
  StaffSection section,
  Meeting meeting,
) => [
  for (final o in all)
    if (o.sectionId != section.sectionId &&
        !o.isLinked &&
        o.courseId == section.courseId &&
        o.meetings.any(
          (m) =>
              m.day == meeting.day &&
              m.start == meeting.start &&
              m.end == meeting.end &&
              m.room == meeting.room &&
              m.kind == meeting.kind,
        ))
      o,
];

/// مجموعات الخانة: "Communication Phase 1-C، 2-C، 3-C" لو بادئتهم واحدة.
String? groupsLabel(List<TimetableSlot> same) {
  final groups = {for (final s in same) ?s.section.groupName}.toList()..sort();
  if (groups.length < 2) return groups.firstOrNull;
  final cut = groups.first.lastIndexOf(' ');
  final prefix = cut < 0 ? '' : groups.first.substring(0, cut + 1);
  if (prefix.isEmpty || !groups.every((g) => g.startsWith(prefix))) {
    return groups.join('، ');
  }
  return prefix +
      groups.map((g) => g.substring(prefix.length)).join('، ');
}

/// أسماء المجموعات في الشعب، بالترتيب.
List<String> timetableGroups(List<StaffSection> sections) =>
    {for (final s in sections) ?s.groupName}.toList()..sort();

/// المجموعة المختارة في الجدول لما مفيش برنامج مختار.
final timetableGroupProvider =
    NotifierProvider<ValueController<String?>, String?>(
      () => ValueController(null),
    );

/// الجدول الأسبوعي بشكل جداول الكلية (الأيام صفوف والفترات أعمدة)، على الاختيار اللي فوق ([SectionsScopeBar]):
/// برنامج مختار = مواد خطته بالسنة والترم (والتعارض بين مواد نفس السنة والترم)،
/// من غير برنامج = مجموعة واحدة زي صفحة الـ PDF، من مجموعات القسم المختار.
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

  /// تعديل الشعبة.
  final void Function(StaffSection section)? onTap;

  /// تعديل الميعاد اللي اتداس عليه (بيغلب [onTap] في الجدول).
  final void Function(StaffSection section, Meeting meeting, List<StaffSection> shared)? onMeetingTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(sectionsSelectionProvider);
    final groupChoice = ref.watch(timetableGroupProvider);
    final sectionsProvider = staffSectionsProvider(semesterId);
    final program = selection.program;
    final planProvider = program == null
        ? null
        : programPrerequisiteMapProvider(program.id);
    final plan = planProvider == null ? null : ref.watch(planProvider);
    final placement = ref.watch(sectionsPlacementProvider);

    final body = AsyncValueView<List<StaffSection>>(
      value: ref.watch(sectionsProvider),
      onRetry: () => ref.invalidate(sectionsProvider),
      loading: const SkeletonList(itemHeight: 90),
      data: (sections) {
        if (program != null) {
          return AsyncValueView<List<CoursePrerequisites>>(
            value: plan!,
            onRetry: () => ref.invalidate(planProvider!),
            loading: const SkeletonList(itemHeight: 90),
            data: (plan) {
              final t = buildTimetable(
                sections,
                plan,
                year: selection.year,
                term: selection.term,
              );
              if (t.slots.isEmpty && t.noMeetings.isEmpty) {
                return EmptyView(
                  icon: Icons.event_busy_outlined,
                  title: context.l10n.timetableEmpty,
                );
              }
              return _timetable(
                context,
                t,
                title: [
                  program.name,
                  if (selection.year != null) planYearLabel(selection.year),
                  if (selection.term != null) planTermLabel(selection.term),
                ].join(' · '),
                showGroup: true,
                all: sections,
                conflictsText: context.l10n.timetableConflicts,
              );
            },
          );
        }

        return AsyncValueView<Map<int, List<CoursePrerequisites>>?>(
          value: placement,
          onRetry: () => ref.invalidate(sectionsProvider),
          loading: const SkeletonList(itemHeight: 90),
          data: (placement) {
            final inScope = [
              for (final s in sections)
                if (sectionInScope(s, placement)) s,
            ];
            final groups = timetableGroups(inScope);
            final group = groups.contains(groupChoice)
                ? groupChoice
                : (groups.isEmpty ? null : groups.first);
            if (group == null) {
              return EmptyView(
                icon: Icons.calendar_view_week_outlined,
                title: context.l10n.timetableNoGroups,
                message: context.l10n.chooseProgramForTimetable,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DropdownMenu<String>(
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
                  ),
                ),
                Expanded(
                  child: _timetable(
                    context,
                    groupTimetable(inScope, group),
                    title: group,
                    all: sections,
                    conflictsText: context.l10n.timetableGroupConflicts,
                  ),
                ),
              ],
            );
          },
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
    required List<StaffSection> all,
    String? title,
    bool showGroup = false,
    required String Function(int count) conflictsText,
  }) {
    final theme = Theme.of(context);
    final shared = showGroup
        ? sharedMeetings(t.slots)
        : [
            for (final s in t.slots) [s],
          ];
    final entries = [
      for (final same in shared)
        for (final s in [same.first])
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
          group: showGroup ? groupsLabel(same) : null,
          linked: s.section.linkedCodes.isEmpty
              ? null
              : (s.section.isLinked
                    ? context.l10n.taughtWithCode(s.section.linkedCodes.first)
                    : context.l10n.alsoTaughtTo(
                        s.section.linkedCodes.join('، '),
                      )),
          clashes: {for (final x in same) ...?t.conflicts[x]},
          onTap: onMeetingTap != null
              ? () => onMeetingTap!(
                  s.section,
                  s.meeting,
                  sharedCopies(all, s.section, s.meeting),
                )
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
            text: conflictsText(
              entries.where((e) => e.clashes.isNotEmpty).length,
            ),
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

/// شاشة الشعب: قائمة، أو الجدول الأسبوعي.
final sectionsTimetableModeProvider =
    NotifierProvider<ValueController<bool>, bool>(() => ValueController(false));

/// زرار "قائمة / الجدول الأسبوعي" (على الموبايل أيقونات بس).
class SectionsModeToggle extends ConsumerWidget {
  const SectionsModeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timetable = ref.watch(sectionsTimetableModeProvider);
    final compact = context.isMobile;
    return SegmentedButton<bool>(
      key: const Key('sections-mode'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: false,
          icon: const Icon(Icons.view_list_outlined),
          tooltip: compact ? context.l10n.sectionsListView : null,
          label: compact ? null : Text(context.l10n.sectionsListView),
        ),
        ButtonSegment(
          value: true,
          icon: const Icon(Icons.calendar_view_week_outlined),
          tooltip: compact ? context.l10n.weeklyTimetable : null,
          label: compact ? null : Text(context.l10n.weeklyTimetable),
        ),
      ],
      selected: {timetable},
      onSelectionChanged: (v) =>
          ref.read(sectionsTimetableModeProvider.notifier).set(v.first),
    );
  }
}

/// الشعب كقائمة ([list]) أو كجدول أسبوعي ([ProgramTimetableView]) على نفس الاختيار،
/// و[header] فوق الاتنين (الفصل والزراير و[SectionsModeToggle] و[SectionsScopeBar]).
class SectionsOrTimetable extends ConsumerWidget {
  const SectionsOrTimetable({
    super.key,
    required this.list,
    required this.header,
    this.semesterId,
    this.onTap,
    this.onMeetingTap,
  });

  /// القائمة، وفوقها الهيدر اللي بيتبعت لها.
  final Widget Function(Widget header) list;
  final Widget header;
  final int? semesterId;
  final void Function(StaffSection section)? onTap;

  /// تعديل الميعاد اللي اتداس عليه (بيغلب [onTap] في الجدول).
  final void Function(StaffSection section, Meeting meeting, List<StaffSection> shared)? onMeetingTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(sectionsTimetableModeProvider)
        ? ProgramTimetableView(
            semesterId: semesterId,
            header: header,
            onTap: onTap,
            onMeetingTap: onMeetingTap,
          )
        : list(header);
  }
}
