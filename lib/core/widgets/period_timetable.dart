import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../layout/breakpoints.dart';
import '../theme/brand.dart';
import '../theme/status_style.dart';
import '../utils/formatters.dart';
import 'async_views.dart';

/// ميعاد واحد في الجدول (محاضرة / سكشن / معمل) بكل اللي بيتكتب في الخانة.
class TimetableEntry {
  const TimetableEntry({
    required this.day,
    required this.start,
    required this.end,
    required this.kind,
    required this.code,
    required this.title,
    this.room,
    this.staff,
    this.group,
    this.linked,
    this.clashes = const {},
    this.onTap,
    this.key,
  });

  /// 0 = الأحد.
  final int day;

  /// "09:00".
  final String start;
  final String end;
  final String kind;
  final String code;
  final String title;
  final String? room;
  final String? staff;

  /// المجموعة (بتتكتب لو الجدول فيه أكتر من مجموعة).
  final String? group;

  /// سطر الربط بين اللوائح (زي "ومعاها: COMP 113").
  final String? linked;

  /// أكواد المواد اللي الميعاد ده متداخل معاها (بيتعلّم بالأحمر).
  final Set<String> clashes;
  final VoidCallback? onTap;
  final Key? key;

  int get startMinutes => minutesOf(start);
  int get endMinutes => minutesOf(end);

  static int minutesOf(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}

/// فترة (عمود) في الجدول.
class TimetablePeriod {
  const TimetablePeriod(this.start, this.end);

  final int start;
  final int end;

  String get label => '${_hhmm(start)} - ${_hhmm(end)}';

  static String _hhmm(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is TimetablePeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// فترات الجدول من المواعيد نفسها: كل ميعاد مش جواه ميعاد أصغر بيبقى فترة،
/// والميعاد الطويل (معمل 3 ساعات) بيغطي الفترات اللي جواه.
List<TimetablePeriod> timetablePeriods(Iterable<TimetableEntry> entries) {
  final pairs = {
    for (final e in entries) TimetablePeriod(e.startMinutes, e.endMinutes),
  };
  final periods = [
    for (final p in pairs)
      if (!pairs.any((q) => q != p && q.start >= p.start && q.end <= p.end)) p,
  ]..sort((a, b) => a.start != b.start ? a.start - b.start : a.end - b.end);
  return periods;
}

/// الأعمدة اللي الميعاد بيغطيها في [periods] (أول وآخر).
(int, int) periodSpan(TimetableEntry e, List<TimetablePeriod> periods) {
  var first = -1, last = -1;
  for (var i = 0; i < periods.length; i++) {
    final p = periods[i];
    if (p.start >= e.startMinutes && p.end <= e.endMinutes) {
      if (first < 0) first = i;
      last = i;
    }
  }
  if (first >= 0) return (first, last);
  // ميعاد مش مطابق لأي فترة: أقرب فترة بيتقاطع معاها
  final i = periods.indexWhere(
    (p) => p.start < e.endMinutes && e.startMinutes < p.end,
  );
  return (i < 0 ? 0 : i, i < 0 ? 0 : i);
}

/// ترتيب أيام الأسبوع الدراسي في مصر: السبت الأول.
const timetableWeekOrder = [6, 0, 1, 2, 3, 4, 5];

/// جدول بشكل جداول الكلية: الأيام صفوف، والفترات أعمدة، وفي كل خانة المادة والمحاضر والقاعة.
/// على الموبايل الأيام في tabs، وكل يوم مواعيده بفتراتها.
class PeriodTimetable extends StatelessWidget {
  const PeriodTimetable({
    super.key,
    required this.entries,
    this.title,
    this.header = const [],
    this.alwaysShowWeek = true,
  });

  final List<TimetableEntry> entries;

  /// عنوان فوق الجدول (زي اسم المجموعة).
  final String? title;

  /// ملاحظات فوق الجدول.
  final List<Widget> header;

  /// السبت لحد الخميس دايمًا (وإلا الأيام اللي فيها مواعيد بس).
  final bool alwaysShowWeek;

  @override
  Widget build(BuildContext context) {
    final used = {for (final e in entries) e.day};
    final days = [
      for (final d in timetableWeekOrder)
        if (used.contains(d) || (alwaysShowWeek && d != 5)) d,
    ];
    final periods = timetablePeriods(entries);
    final theme = Theme.of(context);
    final heading = [
      if (title != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            title!,
            key: const Key('timetable-title'),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleLarge,
          ),
        ),
      ...header,
      const _Legend(),
      const SizedBox(height: 8),
    ];

    if (context.isMobile) {
      final first = days.indexWhere(used.contains);
      return DefaultTabController(
        length: days.length,
        initialIndex: first < 0 ? 0 : first,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: heading,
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
                    _DayColumn(
                      key: Key('day-$d'),
                      day: d,
                      entries: [
                        for (final e in entries)
                          if (e.day == d) e,
                      ]..sort((a, b) => a.startMinutes - b.startMinutes),
                      periods: periods,
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ...heading,
        LayoutBuilder(
          builder: (context, box) {
            final needed = _dayColumn + periods.length * _minPeriodWidth;
            final grid = _Grid(days: days, periods: periods, entries: entries);
            if (box.maxWidth >= needed) return grid;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: needed, child: grid),
            );
          },
        ),
      ],
    );
  }
}

const _dayColumn = 96.0;
const _minPeriodWidth = 170.0;
const _rowHeight = 96.0;

class _Grid extends StatelessWidget {
  const _Grid({
    required this.days,
    required this.periods,
    required this.entries,
  });

  final List<int> days;
  final List<TimetablePeriod> periods;
  final List<TimetableEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final line = BorderSide(color: brand.hairline);

    Widget cell({
      required Widget child,
      int flex = 1,
      Key? key,
      Color? color,
    }) => Expanded(
      flex: flex,
      child: Container(
        key: key,
        constraints: const BoxConstraints(minHeight: _rowHeight),
        decoration: BoxDecoration(
          color: color,
          border: BorderDirectional(end: line, bottom: line),
        ),
        padding: const EdgeInsets.all(4),
        child: child,
      ),
    );

    final headerRow = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: _dayColumn,
          decoration: BoxDecoration(
            border: BorderDirectional(end: line, bottom: line),
          ),
        ),
        for (var i = 0; i < periods.length; i++)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                color: brand.ink.withValues(alpha: 0.06),
                border: BorderDirectional(end: line, bottom: line),
              ),
              child: Column(
                children: [
                  Text(
                    context.l10n.timetablePeriod(i + 1),
                    style: theme.textTheme.titleSmall,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    periods[i].label,
                    textDirection: TextDirection.ltr,
                    style: Brand.numeric(theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    return DecoratedBox(
      key: const Key('period-grid'),
      decoration: BoxDecoration(
        border: BorderDirectional(start: line, top: line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(child: headerRow),
          for (final d in days)
            IntrinsicHeight(
              child: Row(
                key: Key('day-$d'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: _dayColumn,
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minHeight: _rowHeight),
                    decoration: BoxDecoration(
                      color: brand.ink.withValues(alpha: 0.06),
                      border: BorderDirectional(end: line, bottom: line),
                    ),
                    child: Text(dayName(d), style: theme.textTheme.titleSmall),
                  ),
                  ..._dayCells(d, cell),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// خانات اليوم: الميعاد بياخد عرض فتراته، والمتداخلين بيتحطوا فوق بعض في نفس الخانة.
  List<Widget> _dayCells(
    int day,
    Widget Function({required Widget child, int flex, Key? key, Color? color})
    cell,
  ) {
    final spans =
        [
          for (final e in entries)
            if (e.day == day) (entry: e, span: periodSpan(e, periods)),
        ]..sort(
          (a, b) => a.span.$1 != b.span.$1
              ? a.span.$1 - b.span.$1
              : a.entry.startMinutes - b.entry.startMinutes,
        );

    final blocks = <({int from, int to, List<TimetableEntry> items})>[];
    for (final s in spans) {
      if (blocks.isNotEmpty && s.span.$1 <= blocks.last.to) {
        final b = blocks.removeLast();
        blocks.add((
          from: b.from,
          to: s.span.$2 > b.to ? s.span.$2 : b.to,
          items: [...b.items, s.entry],
        ));
      } else {
        blocks.add((from: s.span.$1, to: s.span.$2, items: [s.entry]));
      }
    }

    final out = <Widget>[];
    var col = 0;
    for (final b in blocks) {
      for (; col < b.from; col++) {
        out.add(cell(child: const SizedBox.shrink()));
      }
      out.add(
        cell(
          flex: b.to - b.from + 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < b.items.length; i++) ...[
                if (i > 0) const SizedBox(height: 4),
                Expanded(child: _EntryCell(b.items[i])),
              ],
            ],
          ),
        ),
      );
      col = b.to + 1;
    }
    for (; col < periods.length; col++) {
      out.add(cell(child: const SizedBox.shrink()));
    }
    return out;
  }
}

/// خانة ميعاد: القاعة في الركن، والمادة في النص، والمحاضر تحتها (زي جدول الكلية).
class _EntryCell extends StatelessWidget {
  const _EntryCell(this.e);

  final TimetableEntry e;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = meetingKindColor(context, e.kind);
    final clash = e.clashes.isNotEmpty;
    final border = clash
        ? UiStatus.rejected.color(context)
        : color.withValues(alpha: 0.5);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Tooltip(
      message: [
        '${e.code} ${e.title}',
        '${dayName(e.day)} ${e.start}–${e.end} · ${meetingKindLabel(e.kind)}',
        if (e.room != null && e.room!.isNotEmpty) e.room!,
        if (e.staff != null && e.staff!.isNotEmpty) e.staff!,
        if (e.group != null) e.group!,
        if (e.linked != null) e.linked!,
        if (clash) context.l10n.conflictWith(e.clashes.join('، ')),
      ].join('\n'),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: e.key,
          onTap: e.onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
            decoration: ShapeDecoration(
              color: color.withValues(alpha: 0.10),
              shape: Brand.shape(
                size: 6,
                side: BorderSide(color: border, width: clash ? 2 : 1),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // النوع في البداية والقاعة في الآخر، والقاعة الطويلة (اسم معمل) بتنزل سطر بدل ما تطلع برا الخانة
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meetingKindLabel(e.kind),
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        e.room ?? '',
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Brand.code(
                          context,
                          size: 11,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  e.title,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  e.code,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: Brand.code(context, size: 11),
                ),
                if (e.staff != null && e.staff!.isNotEmpty)
                  Text(
                    e.staff!,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                if (e.group != null)
                  Text(
                    e.group!,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                if (e.linked != null)
                  Text(
                    e.linked!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                if (clash)
                  Text(
                    context.l10n.conflictWith(e.clashes.join('، ')),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: border),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// يوم واحد على الموبايل: المواعيد بالترتيب، وجنب كل واحد رقم فترته.
class _DayColumn extends StatelessWidget {
  const _DayColumn({
    super.key,
    required this.day,
    required this.entries,
    required this.periods,
  });

  final int day;
  final List<TimetableEntry> entries;
  final List<TimetablePeriod> periods;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return EmptyView(
        icon: Icons.event_available_outlined,
        title: context.l10n.noDay,
      );
    }
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final e = entries[i];
        final span = periodSpan(e, periods);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 64,
              child: Column(
                children: [
                  Text(
                    context.l10n.timetablePeriod(span.$1 + 1),
                    style: theme.textTheme.labelMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    e.start,
                    style: Brand.numeric(theme.textTheme.bodySmall),
                  ),
                  Text(e.end, style: Brand.numeric(theme.textTheme.bodySmall)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _EntryCell(e)),
          ],
        );
      },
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
              decoration: Brand.tint(
                meetingKindColor(context, k),
                size: 3,
                alpha: 0.6,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              meetingKindLabel(k),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
    ],
  );
}
