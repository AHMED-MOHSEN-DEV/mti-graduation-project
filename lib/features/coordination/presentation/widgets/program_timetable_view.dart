import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../admin/data/prerequisite_models.dart';
import '../../../admin/providers/admin_providers.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../courses/data/offered_section.dart';
import '../../../courses/providers/courses_providers.dart';
import '../../data/coordination_models.dart';
import '../../providers/coordination_providers.dart';

/// البرنامج والسنة والترم المختارين في الجدول الأسبوعي.
final timetableProgramProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));
final timetableYearProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));
final timetableTermProvider =
    NotifierProvider<ValueController<int?>, int?>(() => ValueController(null));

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
({List<TimetableSlot> slots, Map<TimetableSlot, Set<String>> conflicts, List<StaffSection> noMeetings})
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
      slots.add(TimetableSlot(
        section: s,
        meeting: m,
        planYear: course.planYear,
        planTerm: course.planTerm,
      ));
    }
  }
  final conflicts = <TimetableSlot, Set<String>>{};
  for (var i = 0; i < slots.length; i++) {
    for (var j = i + 1; j < slots.length; j++) {
      final a = slots[i], b = slots[j];
      if (a.section.courseId == b.section.courseId) continue;
      if (a.planYear == null || a.planYear != b.planYear || a.planTerm != b.planTerm) continue;
      if (!a.overlaps(b)) continue;
      conflicts.putIfAbsent(a, () => {}).add(b.section.code);
      conflicts.putIfAbsent(b, () => {}).add(a.section.code);
    }
  }
  return (slots: slots, conflicts: conflicts, noMeetings: noMeetings);
}

/// الجدول الأسبوعي لبرنامج: محاضرات وتمارين (سكاشن) ومعامل، بالسنة والترم.
/// على الديسكتوب جدول كامل (يوم في كل عمود)، وعلى الموبايل الأيام في tabs.
class ProgramTimetableView extends ConsumerWidget {
  const ProgramTimetableView({super.key, this.semesterId, this.header, this.onTap});

  /// null = الفصل الحالي.
  final int? semesterId;
  final Widget? header;

  /// الأدمن: تعديل الشعبة. المنسق: تفاصيلها.
  final void Function(StaffSection section)? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programs = ref.watch(accountScopeProvider).value?.programs ?? const [];
    final chosen = ref.watch(timetableProgramProvider);
    final programId = chosen ?? (programs.length == 1 ? programs.single.id : null);
    final year = ref.watch(timetableYearProvider);
    final term = ref.watch(timetableTermProvider);

    final filters = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DropdownMenu<int>(
            key: const Key('timetable-program'),
            initialSelection: programId,
            label: Text(context.l10n.program),
            width: context.isMobile ? 240 : 300,
            dropdownMenuEntries: [
              for (final p in programs)
                DropdownMenuEntry(value: p.id, label: '${p.code} · ${p.name}'),
            ],
            onSelected: (id) => ref.read(timetableProgramProvider.notifier).set(id),
          ),
          DropdownMenu<int?>(
            key: const Key('timetable-year'),
            initialSelection: year,
            label: Text(context.l10n.allYears),
            width: 190,
            dropdownMenuEntries: [
              DropdownMenuEntry(value: null, label: context.l10n.allYears),
              for (final y in const [0, 1, 2, 3, 4])
                DropdownMenuEntry(value: y, label: planYearLabel(y)),
            ],
            onSelected: (y) => ref.read(timetableYearProvider.notifier).set(y),
          ),
          SegmentedButton<int?>(
            key: const Key('timetable-term'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: null, label: Text(context.l10n.allTerms)),
              ButtonSegment(value: 1, label: Text(planTermLabel(1))),
              ButtonSegment(value: 2, label: Text(planTermLabel(2))),
            ],
            selected: {term},
            onSelectionChanged: (v) =>
                ref.read(timetableTermProvider.notifier).set(v.first),
          ),
        ],
      ),
    );

    Widget body;
    if (programId == null) {
      body = EmptyView(
        icon: Icons.calendar_view_week_outlined,
        title: context.l10n.chooseProgramForTimetable,
      );
    } else {
      final sectionsProvider = staffSectionsProvider(semesterId);
      final planProvider = programPrerequisiteMapProvider(programId);
      final sections = ref.watch(sectionsProvider);
      final plan = ref.watch(planProvider);
      body = AsyncValueView<List<StaffSection>>(
        value: sections,
        onRetry: () => ref.invalidate(sectionsProvider),
        loading: const SkeletonList(itemHeight: 90),
        data: (sections) => AsyncValueView<List<CoursePrerequisites>>(
          value: plan,
          onRetry: () => ref.invalidate(planProvider),
          loading: const SkeletonList(itemHeight: 90),
          data: (plan) {
            final t = buildTimetable(sections, plan, year: year, term: term);
            if (t.slots.isEmpty && t.noMeetings.isEmpty) {
              return EmptyView(
                icon: Icons.event_busy_outlined,
                title: context.l10n.timetableEmpty,
              );
            }
            return _TimetableBody(
              slots: t.slots,
              conflicts: t.conflicts,
              noMeetings: t.noMeetings,
              onTap: onTap,
            );
          },
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        filters,
        Expanded(child: body),
      ],
    );
  }
}

/// ترتيب أيام الأسبوع الدراسي في مصر: السبت الأول.
const _weekOrder = [6, 0, 1, 2, 3, 4, 5];

class _TimetableBody extends StatelessWidget {
  const _TimetableBody({
    required this.slots,
    required this.conflicts,
    required this.noMeetings,
    this.onTap,
  });

  final List<TimetableSlot> slots;
  final Map<TimetableSlot, Set<String>> conflicts;
  final List<StaffSection> noMeetings;
  final void Function(StaffSection section)? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usedDays = {for (final s in slots) s.meeting.day};
    // السبت لحد الخميس دايمًا، والجمعة لو فيها مواعيد
    final days = [
      for (final d in _weekOrder)
        if (d != 5 || usedDays.contains(5)) d,
    ];

    final notes = [
      if (conflicts.isNotEmpty)
        _Notice(
          key: const Key('timetable-conflicts'),
          status: UiStatus.rejected,
          text: context.l10n.timetableConflicts(conflicts.length),
        ),
      if (noMeetings.isNotEmpty)
        _Notice(
          status: UiStatus.warning,
          text: context.l10n.sectionsWithoutMeetings(
            noMeetings.map((s) => '${s.code}/${s.sectionNo}').join('، '),
          ),
        ),
      if (onTap != null && slots.isNotEmpty)
        Text(
          context.l10n.timetableEditHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      const SizedBox(height: 4),
      const _Legend(),
    ];

    if (context.isMobile) {
      // أول يوم فيه مواعيد
      final first = days.indexWhere(usedDays.contains);
      return DefaultTabController(
        length: days.length,
        initialIndex: first < 0 ? 0 : first,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: notes,
              ),
            ),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [for (final d in days) Tab(text: dayName(d))],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final d in days)
                    _DayList(
                      slots: [
                        for (final s in slots)
                          if (s.meeting.day == d) s,
                      ]..sort((a, b) => a.startMinutes.compareTo(b.startMinutes)),
                      conflicts: conflicts,
                      onTap: onTap,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        ...notes,
        const SizedBox(height: 8),
        _WeekGrid(days: days, slots: slots, conflicts: conflicts, onTap: onTap),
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

/// لون كل نوع ميعاد: محاضرة / تمارين (سكشن) / معمل.
Color meetingKindColor(BuildContext context, String kind) {
  final scheme = Theme.of(context).colorScheme;
  return switch (kind) {
    'lecture' => scheme.primary,
    'tutorial' => UiStatus.approved.color(context),
    'lab' => UiStatus.inCart.color(context),
    _ => scheme.outline,
  };
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 4,
    children: [
      for (final k in const ['lecture', 'tutorial', 'lab'])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: Brand.tint(meetingKindColor(context, k), size: 3, alpha: 0.6),
            ),
            const SizedBox(width: 6),
            Text(meetingKindLabel(k), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
    ],
  );
}

/// الأسبوع كله: يوم في كل عمود، والمواعيد متحطة بوقتها، والمتداخلين جنب بعض.
class _WeekGrid extends StatelessWidget {
  const _WeekGrid({
    required this.days,
    required this.slots,
    required this.conflicts,
    this.onTap,
  });

  final List<int> days;
  final List<TimetableSlot> slots;
  final Map<TimetableSlot, Set<String>> conflicts;
  final void Function(StaffSection section)? onTap;

  static const _hourHeight = 64.0;
  static const _timeColumn = 52.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    var from = 8 * 60, to = 16 * 60;
    for (final s in slots) {
      if (s.startMinutes < from) from = s.startMinutes ~/ 60 * 60;
      if (s.endMinutes > to) to = (s.endMinutes + 59) ~/ 60 * 60;
    }
    final hours = (to - from) ~/ 60;
    final height = hours * _hourHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(width: _timeColumn),
            for (final d in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    dayName(d),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _timeColumn,
                child: Stack(
                  children: [
                    for (var h = 0; h < hours; h++)
                      Positioned(
                        top: h * _hourHeight,
                        left: 0,
                        right: 0,
                        child: Text(
                          '${((from ~/ 60) + h).toString().padLeft(2, '0')}:00',
                          textAlign: TextAlign.center,
                          style: Brand.numeric(theme.textTheme.bodySmall),
                        ),
                      ),
                  ],
                ),
              ),
              for (final d in days)
                Expanded(
                  child: Container(
                    key: Key('timetable-day-$d'),
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(color: brand.hairline),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, box) => Stack(
                        children: [
                          for (var h = 1; h < hours; h++)
                            Positioned(
                              top: h * _hourHeight,
                              left: 0,
                              right: 0,
                              child: Divider(height: 1, color: brand.hairline),
                            ),
                          ..._placed(context, d, box.maxWidth, from),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// المواعيد المتداخلة في نفس اليوم بتتقسم على حارات جنب بعض.
  List<Widget> _placed(BuildContext context, int day, double width, int from) {
    final mine = [
      for (final s in slots)
        if (s.meeting.day == day) s,
    ]..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    final lanes = <List<TimetableSlot>>[];
    final laneOf = <TimetableSlot, int>{};
    for (final s in mine) {
      var lane = lanes.indexWhere((l) => l.last.endMinutes <= s.startMinutes);
      if (lane < 0) {
        lanes.add([s]);
        lane = lanes.length - 1;
      } else {
        lanes[lane].add(s);
      }
      laneOf[s] = lane;
    }
    final laneWidth = width / (lanes.isEmpty ? 1 : lanes.length);
    return [
      for (final s in mine)
        PositionedDirectional(
          top: (s.startMinutes - from) / 60 * _hourHeight,
          height: (s.endMinutes - s.startMinutes) / 60 * _hourHeight,
          start: laneOf[s]! * laneWidth + 2,
          width: laneWidth - 4,
          child: _SlotCard(s, clashes: conflicts[s], onTap: onTap, compact: true),
        ),
    ];
  }
}

class _DayList extends StatelessWidget {
  const _DayList({required this.slots, required this.conflicts, this.onTap});

  final List<TimetableSlot> slots;
  final Map<TimetableSlot, Set<String>> conflicts;
  final void Function(StaffSection section)? onTap;

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return EmptyView(icon: Icons.event_available_outlined, title: context.l10n.noDay);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: slots.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) =>
          _SlotCard(slots[i], clashes: conflicts[slots[i]], onTap: onTap),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard(this.slot, {this.clashes, this.onTap, this.compact = false});

  final TimetableSlot slot;
  final Set<String>? clashes;
  final void Function(StaffSection section)? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = meetingKindColor(context, slot.meeting.kind);
    final clash = clashes != null && clashes!.isNotEmpty;
    final border = clash ? UiStatus.rejected.color(context) : color;
    final m = slot.meeting;
    final details = [
      meetingKindLabel(m.kind),
      context.l10n.section2(slot.section.sectionNo),
      if (m.room != null && m.room!.isNotEmpty) m.room!,
      if (!compact) '${m.start}–${m.end}',
      if (!compact && slot.section.groupName != null) slot.section.groupName!,
      if (!compact && (m.staff ?? slot.section.instructorName) != null)
        (m.staff ?? slot.section.instructorName)!,
    ].join(' · ');

    return Tooltip(
      message: [
        '${slot.section.code} ${slot.section.title}',
        '${dayName(m.day)} ${m.start}–${m.end}',
        details,
        if (clash) context.l10n.conflictWith(clashes!.join('، ')),
      ].join('\n'),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('slot-${slot.section.sectionId}-${m.day}-${m.start}'),
          onTap: onTap == null ? null : () => onTap!(slot.section),
          child: Container(
            padding: EdgeInsets.all(compact ? 4 : 10),
            decoration: ShapeDecoration(
              color: color.withValues(alpha: 0.12),
              shape: Brand.shape(
                size: compact ? 4 : Brand.cut,
                side: BorderSide(color: border, width: clash ? 2 : 1),
              ),
            ),
            child: ClipRect(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    slot.section.code,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Brand.code(context, color: theme.colorScheme.onSurface),
                  ),
                  if (!compact)
                    Text(slot.section.title, style: theme.textTheme.titleSmall),
                  Text(
                    details,
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                  if (clash && !compact)
                    Text(
                      context.l10n.conflictWith(clashes!.join('، ')),
                      style: theme.textTheme.bodySmall?.copyWith(color: border),
                    ),
                ],
              ),
            ),
          ),
        ),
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
  });

  /// القائمة، وفوقها الهيدر اللي بيتبعت لها.
  final Widget Function(Widget header) list;
  final int? semesterId;
  final Widget? header;
  final void Function(StaffSection section)? onTap;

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
        ? ProgramTimetableView(semesterId: semesterId, header: top, onTap: onTap)
        : list(top);
  }
}
