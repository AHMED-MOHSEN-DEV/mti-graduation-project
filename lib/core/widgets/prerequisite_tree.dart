import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../layout/breakpoints.dart';
import '../theme/app_theme.dart';
import '../theme/status_style.dart';
import '../utils/formatters.dart';

/// مادة في شجرة المتطلبات. [prerequisites] أكواد المواد اللي لازم تتنجح قبلها.
class TreeCourse {
  const TreeCourse({
    required this.code,
    required this.title,
    required this.credits,
    this.id,
    this.year,
    this.term,
    this.prerequisites = const [],
    this.status,
    this.statusLabel,
    this.elective = false,
  });

  final int? id;
  final String code;
  final String title;
  final int credits;

  /// مكانها في الخطة (0 = إعدادي، والترم 1 / 2)، أو null = آخر عمود.
  final int? year;
  final int? term;
  final List<String> prerequisites;

  /// لون الحالة (للطالب). null = محايد.
  final UiStatus? status;
  final String? statusLabel;
  final bool elective;
}

/// عنصر في دليل الألوان فوق الشجرة.
class TreeLegendItem {
  const TreeLegendItem(this.status, this.label);

  /// null = محايد (متبقية).
  final UiStatus? status;
  final String label;
}

/// شجرة المتطلبات: عمود لكل ترم في الخطة، وخطوط بتوصل كل مادة بالمواد اللي بتفتحها.
///
/// - الضغط على مادة بيعلّم سلسلتها كلها (اللي قبلها بالأزرق، واللي بتفتحها بالبرتقالي)
///   ويفتح كارت تحت فيه المتطلبات والمواد اللي بتفتحها، وزرار [openLabel].
/// - على الديسكتوب: المرور بالماوس بيعلّم السلسلة، والعجلة / الأزرار للتكبير.
/// - على الموبايل: سحب وتكبير بالصوابع.
/// الشجرة بتعرض بس؛ الحالات والقواعد جاية جاهزة من الداتابيز.
class PrerequisiteTree extends StatefulWidget {
  const PrerequisiteTree({
    super.key,
    required this.courses,
    this.legend = const [],
    this.onOpen,
    this.openLabel,
    this.header,
    this.toolbarLeading,
    this.onlyLinkedByDefault = false,
  });

  final List<TreeCourse> courses;
  final List<TreeLegendItem> legend;

  /// زرار في كارت المادة المختارة (التفاصيل للطالب، إدارة المتطلبات للأدمن).
  final ValueChanged<TreeCourse>? onOpen;
  final String? openLabel;

  /// بيتعرض فوق شريط الأدوات (ملخص الخطة مثلًا).
  final Widget? header;

  /// أول عنصر في شريط الأدوات (اختيار البرنامج مثلًا).
  final Widget? toolbarLeading;
  final bool onlyLinkedByDefault;

  static const nodeWidth = 204.0;
  static const nodeHeight = 98.0;

  @override
  State<PrerequisiteTree> createState() => _PrerequisiteTreeState();
}

class _PrerequisiteTreeState extends State<PrerequisiteTree>
    with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  Animation<Matrix4>? _matrixAnim;

  late bool _onlyLinked = widget.onlyLinkedByDefault;
  String? _hovered;
  String? _selected;
  String _query = '';
  Size _viewport = Size.zero;
  bool _placed = false;

  _TreeGraph? _graph;
  _TreeLayout? _layout;
  TextDirection? _layoutDirection;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      final a = _matrixAnim;
      if (a != null) _transform.value = a.value;
    });
  }

  @override
  void didUpdateWidget(PrerequisiteTree old) {
    super.didUpdateWidget(old);
    if (!identical(old.courses, widget.courses)) {
      _graph = null;
      _layout = null;
      if (_selected != null &&
          !widget.courses.any((c) => c.code == _selected)) {
        _selected = null;
      }
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  _TreeGraph get graph => _graph ??= _TreeGraph(widget.courses);

  _TreeLayout layoutFor(TextDirection direction) {
    if (_layout == null || _layoutDirection != direction) {
      _layout = _TreeLayout.build(
        graph,
        onlyLinked: _onlyLinked,
        rtl: direction == TextDirection.rtl,
      );
      _layoutDirection = direction;
    }
    return _layout!;
  }

  void _setOnlyLinked(bool value) => setState(() {
    _onlyLinked = value;
    _layout = null;
    _placed = false;
    if (_selected != null && value && !graph.isLinked(_selected!)) {
      _selected = null;
    }
  });

  // ---------- التحريك والتكبير ----------

  double get _scale => _transform.value.getMaxScaleOnAxis();

  void _animateTo(Matrix4 target) {
    _matrixAnim = Matrix4Tween(
      begin: _transform.value,
      end: target,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward(from: 0);
  }

  Matrix4 _matrix(double scale, Offset translation) => Matrix4.identity()
    ..translateByDouble(translation.dx, translation.dy, 0, 1)
    ..scaleByDouble(scale, scale, 1, 1);

  /// الوضع الأول: بداية الشجرة (يمين في العربي، شمال في الإنجليزي) بالحجم الطبيعي،
  /// أو الشجرة كلها لو بتكفي.
  void _placeInitially(_TreeLayout layout) {
    if (_placed || _viewport == Size.zero) return;
    _placed = true;
    final fits = layout.size.width <= _viewport.width;
    final dx = fits
        ? (_viewport.width - layout.size.width) / 2
        : (layout.rtl ? _viewport.width - layout.size.width : 0.0);
    _transform.value = _matrix(1, Offset(dx, 0));
  }

  void _fit(_TreeLayout layout) {
    if (_viewport == Size.zero) return;
    final s = math
        .min(
          _viewport.width / layout.size.width,
          _viewport.height / layout.size.height,
        )
        .clamp(0.3, 1.0);
    _animateTo(
      _matrix(
        s,
        Offset(
          (_viewport.width - layout.size.width * s) / 2,
          math.max(0, (_viewport.height - layout.size.height * s) / 2),
        ),
      ),
    );
  }

  void _zoom(double factor) {
    final s = (_scale * factor).clamp(0.3, 2.0);
    final center = _viewport.center(Offset.zero);
    final scene = _transform.toScene(center);
    _animateTo(_matrix(s, center - scene * s));
  }

  void _centerOn(String code) {
    final rect = _layout?.rects[code];
    if (rect == null || _viewport == Size.zero) return;
    final s = math.max(_scale, 0.8);
    // الكارت اللي تحت بياخد جزء من الشاشة، فالمادة بتتحط فوق النص شوية
    final target = Offset(_viewport.width / 2, _viewport.height * 0.38);
    _animateTo(_matrix(s, target - rect.center * s));
  }

  // ---------- الاختيار ----------

  void _select(String? code, {bool center = false}) {
    setState(() => _selected = code == _selected && !center ? null : code);
    if (code == null || _selected == null) return;
    // الكارت بيظهر تحت: لو المادة هتستخبى وراه، الشجرة بتتحرك
    final rect = _layout?.rects[code];
    final onScreen = rect == null
        ? null
        : MatrixUtils.transformRect(_transform.value, rect);
    if (center ||
        (onScreen != null && onScreen.bottom > _viewport.height * 0.55)) {
      _centerOn(code);
    }
  }

  void _search(String query) {
    final match = graph.firstMatch(query, _layout?.rects.keys.toSet());
    if (match != null) _select(match, center: true);
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final layout = layoutFor(direction);
    final focus = _hovered ?? _selected;
    final chain = focus == null ? null : graph.chainOf(focus);
    final matches = _query.trim().isEmpty || focus != null
        ? null
        : graph.matching(_query);
    final selected = _selected == null ? null : graph.byCode[_selected];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?widget.header,
        _Toolbar(
          leading: widget.toolbarLeading,
          legend: widget.legend,
          onlyLinked: _onlyLinked,
          onOnlyLinked: _setOnlyLinked,
          onQuery: (q) => setState(() => _query = q),
          onSearch: _search,
          onZoomIn: () => _zoom(1.25),
          onZoomOut: () => _zoom(0.8),
          onFit: () => _fit(layout),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              _viewport = constraints.biggest;
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => mounted ? _placeInitially(layout) : null,
              );
              return ClipRect(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: InteractiveViewer(
                        key: const Key('prerequisite-tree'),
                        transformationController: _transform,
                        constrained: false,
                        minScale: 0.3,
                        maxScale: 2,
                        boundaryMargin: const EdgeInsets.all(240),
                        onInteractionStart: (_) => _anim.stop(),
                        child: _Canvas(
                          layout: layout,
                          graph: graph,
                          focus: focus,
                          chain: chain,
                          matches: matches,
                          selected: _selected,
                          onTap: (code) => _select(code),
                          onHover: (code) => setState(() => _hovered = code),
                        ),
                      ),
                    ),
                    if (layout.rects.isEmpty)
                      Center(
                        child: Text(
                          context.l10n.treeNothingLinked,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    if (selected == null && layout.rects.isNotEmpty)
                      PositionedDirectional(
                        bottom: 12,
                        start: 12,
                        child: _HintPill(context.l10n.treeTapHint),
                      ),
                    if (selected != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Center(
                          child: _SelectionCard(
                            key: ValueKey(selected.code),
                            course: selected,
                            graph: graph,
                            openLabel: widget.openLabel,
                            onOpen: widget.onOpen,
                            onClose: () => _select(null, center: false),
                            onJump: (code) => _select(code, center: true),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------- البيانات والترتيب ----------

class _TreeGraph {
  _TreeGraph(List<TreeCourse> courses)
    : byCode = {for (final c in courses) c.code: c} {
    for (final c in courses) {
      final pre = [
        for (final p in c.prerequisites)
          if (byCode.containsKey(p) && p != c.code) p,
      ];
      prereqs[c.code] = pre;
      unlocks.putIfAbsent(c.code, () => []);
      for (final p in pre) {
        unlocks.putIfAbsent(p, () => []).add(c.code);
      }
    }
  }

  final Map<String, TreeCourse> byCode;
  final Map<String, List<String>> prereqs = {};
  final Map<String, List<String>> unlocks = {};
  final Map<String, _Chain> _chains = {};

  bool isLinked(String code) =>
      (prereqs[code]?.isNotEmpty ?? false) ||
      (unlocks[code]?.isNotEmpty ?? false);

  Set<String> _walk(String from, Map<String, List<String>> edges) {
    final seen = <String>{};
    final stack = [...?edges[from]];
    while (stack.isNotEmpty) {
      final c = stack.removeLast();
      if (c != from && seen.add(c)) stack.addAll(edges[c] ?? const []);
    }
    return seen;
  }

  _Chain chainOf(String code) => _chains.putIfAbsent(
    code,
    () =>
        _Chain(code, before: _walk(code, prereqs), after: _walk(code, unlocks)),
  );

  static bool _matches(TreeCourse c, String q) {
    final code = c.code.toLowerCase();
    return code.contains(q) ||
        code.replaceAll(' ', '').contains(q.replaceAll(' ', '')) ||
        c.title.toLowerCase().contains(q);
  }

  Set<String> matching(String query) {
    final q = query.trim().toLowerCase();
    return {
      for (final c in byCode.values)
        if (_matches(c, q)) c.code,
    };
  }

  String? firstMatch(String query, Set<String>? within) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return null;
    for (final c in byCode.values) {
      if ((within == null || within.contains(c.code)) && _matches(c, q)) {
        return c.code;
      }
    }
    return null;
  }
}

class _Chain {
  _Chain(this.code, {required this.before, required this.after});

  final String code;

  /// كل اللي لازم يتنجح قبلها (مباشر وغير مباشر).
  final Set<String> before;

  /// كل اللي بتفتحه (مباشر وغير مباشر).
  final Set<String> after;

  bool contains(String c) =>
      c == code || before.contains(c) || after.contains(c);
}

class _TreeColumn {
  _TreeColumn(this.year, this.term, this.codes);

  final int? year;
  final int? term;
  List<String> codes;
  double x = 0;
  int credits = 0;
}

class _YearBand {
  _YearBand(this.year, this.rect);

  final int? year;
  final Rect rect;
}

class _TreeLayout {
  _TreeLayout._(this.rects, this.columns, this.bands, this.size, this.rtl);

  final Map<String, Rect> rects;
  final List<_TreeColumn> columns;
  final List<_YearBand> bands;
  final Size size;
  final bool rtl;

  static const _colGap = 84.0;
  static const _bandGap = 28.0;
  static const _rowGap = 14.0;
  static const _pad = 28.0;
  static const headerHeight = 84.0;

  static _TreeLayout build(
    _TreeGraph graph, {
    required bool onlyLinked,
    required bool rtl,
  }) {
    const w = PrerequisiteTree.nodeWidth;
    const h = PrerequisiteTree.nodeHeight;

    final visible = [
      for (final c in graph.byCode.values)
        if (!onlyLinked || graph.isLinked(c.code)) c,
    ];

    // عمود لكل (سنة، ترم) بالترتيب، والمواد اللي ملهاش مكان في الآخر
    int slotKey(TreeCourse c) =>
        (c.year ?? 99) * 10 + (c.year == null ? 0 : c.term ?? 0);
    final bySlot = <int, List<TreeCourse>>{};
    for (final c in visible) {
      bySlot.putIfAbsent(slotKey(c), () => []).add(c);
    }
    final keys = bySlot.keys.toList()..sort();
    final columns = [
      for (final k in keys)
        _TreeColumn(
          bySlot[k]!.first.year,
          bySlot[k]!.first.year == null ? null : bySlot[k]!.first.term,
          [
            for (final c
                in bySlot[k]!..sort((a, b) => a.code.compareTo(b.code)))
              c.code,
          ],
        )..credits = bySlot[k]!.fold(0, (s, c) => s + c.credits),
    ];

    // ترتيب المواد جوه كل عمود جنب متطلباتها، عشان الخطوط متتقاطعش كتير (barycenter)
    final index = <String, double>{};
    void reindex() {
      for (final col in columns) {
        for (var i = 0; i < col.codes.length; i++) {
          index[col.codes[i]] = i.toDouble();
        }
      }
    }

    reindex();
    for (var sweep = 0; sweep < 4; sweep++) {
      final forward = sweep.isEven;
      final order = forward
          ? List.generate(columns.length, (i) => i)
          : List.generate(columns.length, (i) => columns.length - 1 - i);
      for (final ci in order) {
        final col = columns[ci];
        double key(String code) {
          final neighbours = [
            for (final n
                in (forward ? graph.prereqs[code] : graph.unlocks[code]) ??
                    const <String>[])
              if (index.containsKey(n)) index[n]!,
          ];
          if (neighbours.isEmpty) return index[code]!;
          return neighbours.reduce((a, b) => a + b) / neighbours.length;
        }

        final keyed = {for (final c in col.codes) c: key(c)};
        col.codes = [...col.codes]
          ..sort((a, b) {
            final cmp = keyed[a]!.compareTo(keyed[b]!);
            return cmp != 0 ? cmp : index[a]!.compareTo(index[b]!);
          });
        for (var i = 0; i < col.codes.length; i++) {
          index[col.codes[i]] = i.toDouble();
        }
      }
    }

    // الأماكن (من الشمال لليمين، وبعدين بتتعكس للعربي)
    var x = _pad;
    int? lastYear = -1;
    for (final col in columns) {
      if (lastYear != -1 && col.year != lastYear) x += _bandGap;
      col.x = x;
      x += w + _colGap;
      lastYear = col.year;
    }
    final width = x - _colGap + _pad;
    final tallest = columns.fold<int>(0, (m, c) => math.max(m, c.codes.length));
    final height =
        headerHeight +
        tallest * (h + _rowGap) -
        (tallest > 0 ? _rowGap : 0) +
        _pad;

    double vx(double lx, double width_) => rtl ? width - lx - width_ : lx;

    final rects = <String, Rect>{};
    for (final col in columns) {
      for (var i = 0; i < col.codes.length; i++) {
        rects[col.codes[i]] = Rect.fromLTWH(
          vx(col.x, w),
          headerHeight + i * (h + _rowGap),
          w,
          h,
        );
      }
    }

    final bands = <_YearBand>[];
    for (var i = 0; i < columns.length;) {
      var j = i;
      while (j + 1 < columns.length && columns[j + 1].year == columns[i].year) {
        j++;
      }
      final left = columns[i].x - 14;
      final right = columns[j].x + w + 14;
      bands.add(
        _YearBand(
          columns[i].year,
          Rect.fromLTRB(
            vx(left, right - left),
            8,
            vx(left, right - left) + right - left,
            height - 8,
          ),
        ),
      );
      i = j + 1;
    }
    for (final col in columns) {
      col.x = vx(col.x, w);
    }

    return _TreeLayout._(rects, columns, bands, Size(width, height), rtl);
  }
}

// ---------- الرسم ----------

class _Canvas extends StatelessWidget {
  const _Canvas({
    required this.layout,
    required this.graph,
    required this.focus,
    required this.chain,
    required this.matches,
    required this.selected,
    required this.onTap,
    required this.onHover,
  });

  final _TreeLayout layout;
  final _TreeGraph graph;
  final String? focus;
  final _Chain? chain;
  final Set<String>? matches;
  final String? selected;
  final ValueChanged<String> onTap;
  final ValueChanged<String?> onHover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    return SizedBox.fromSize(
      size: layout.size,
      child: Stack(
        children: [
          // خلفية لكل سنة
          for (final (i, band) in layout.bands.indexed)
            Positioned.fromRect(
              rect: band.rect,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: i.isEven
                      ? scheme.primary.withValues(alpha: dark ? 0.07 : 0.045)
                      : scheme.surfaceContainerHigh.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Text(
                      planYearLabel(band.year),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          for (final col in layout.columns)
            Positioned(
              left: col.x,
              top: 40,
              width: PrerequisiteTree.nodeWidth,
              child: Text(
                col.year == null
                    ? creditsLabel(col.credits)
                    : '${planTermLabel(col.term)} · ${creditsLabel(col.credits)}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _EdgesPainter(
                  layout: layout,
                  graph: graph,
                  chain: chain,
                  matches: matches,
                  neutral: scheme.outline,
                  passed: UiStatus.approved.color(context),
                  before: scheme.primary,
                  after: AppTheme.brandOrange,
                ),
              ),
            ),
          ),
          for (final entry in layout.rects.entries)
            Positioned.fromRect(
              rect: entry.value,
              child: _NodeCard(
                course: graph.byCode[entry.key]!,
                unlocks: graph.unlocks[entry.key]?.length ?? 0,
                role: chain == null
                    ? _NodeRole.none
                    : entry.key == chain!.code
                    ? _NodeRole.focus
                    : chain!.before.contains(entry.key)
                    ? _NodeRole.before
                    : chain!.after.contains(entry.key)
                    ? _NodeRole.after
                    : _NodeRole.dimmed,
                matched: matches?.contains(entry.key),
                selected: entry.key == selected,
                onTap: () => onTap(entry.key),
                onHover: onHover,
              ),
            ),
        ],
      ),
    );
  }
}

enum _NodeRole { none, focus, before, after, dimmed }

class _NodeCard extends StatelessWidget {
  const _NodeCard({
    required this.course,
    required this.unlocks,
    required this.role,
    required this.matched,
    required this.selected,
    required this.onTap,
    required this.onHover,
  });

  final TreeCourse course;
  final int unlocks;
  final _NodeRole role;

  /// null = مفيش بحث.
  final bool? matched;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<String?> onHover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = course.status;
    final accent = status?.color(context) ?? scheme.outlineVariant;
    final dimmed = role == _NodeRole.dimmed || matched == false;
    final ring = switch (role) {
      _NodeRole.focus => scheme.primary,
      _NodeRole.before => scheme.primary.withValues(alpha: 0.55),
      _NodeRole.after => AppTheme.brandOrange.withValues(alpha: 0.7),
      _ when matched == true => AppTheme.brandOrange,
      _ => scheme.outlineVariant,
    };
    final emphasized = role == _NodeRole.focus || selected;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: dimmed ? 0.22 : 1,
      child: MouseRegion(
        onEnter: (_) => onHover(course.code),
        onExit: (_) => onHover(null),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(
                  alpha: emphasized ? 0.18 : 0.06,
                ),
                blurRadius: emphasized ? 18 : 6,
                offset: Offset(0, emphasized ? 6 : 2),
              ),
            ],
          ),
          child: Material(
            color: status == UiStatus.approved
                ? Color.alphaBlend(
                    status!.background(context),
                    scheme.surfaceContainerLowest,
                  )
                : scheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: ring,
                width: role == _NodeRole.none && matched != true ? 1 : 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key('tree-node-${course.code}'),
              onTap: onTap,
              child: Container(
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(color: accent, width: 5),
                  ),
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          course.code,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontFamily: AppTheme.monoFontFamily,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                        const Spacer(),
                        if (course.elective)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: Icon(
                              Icons.alt_route,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        Text(
                          '${course.credits}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          Icons.schedule,
                          size: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (status != null) ...[
                          Icon(status.icon, size: 14, color: accent),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            course.statusLabel ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color:
                                  status?.color(context) ??
                                  scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (unlocks > 0)
                          Tooltip(
                            message: context.l10n.treeUnlocksCount(unlocks),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.brandOrange.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.key_rounded,
                                    size: 12,
                                    color: AppTheme.brandOrange,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '$unlocks',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppTheme.brandOrange,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EdgesPainter extends CustomPainter {
  _EdgesPainter({
    required this.layout,
    required this.graph,
    required this.chain,
    required this.matches,
    required this.neutral,
    required this.passed,
    required this.before,
    required this.after,
  });

  final _TreeLayout layout;
  final _TreeGraph graph;
  final _Chain? chain;
  final Set<String>? matches;
  final Color neutral;
  final Color passed;
  final Color before;
  final Color after;

  @override
  void paint(Canvas canvas, Size size) {
    // الخطوط الباهتة الأول، وبعدها السلسلة المختارة فوقها
    final highlighted = <(Rect, Rect, Color)>[];
    for (final entry in graph.prereqs.entries) {
      final to = layout.rects[entry.key];
      if (to == null) continue;
      for (final fromCode in entry.value) {
        final from = layout.rects[fromCode];
        if (from == null) continue;
        final c = chain;
        if (c != null) {
          final inBefore =
              (entry.key == c.code || c.before.contains(entry.key)) &&
              c.before.contains(fromCode);
          final inAfter =
              (fromCode == c.code || c.after.contains(fromCode)) &&
              c.after.contains(entry.key);
          if (inBefore || inAfter) {
            highlighted.add((from, to, inBefore ? before : after));
            continue;
          }
          _edge(canvas, from, to, neutral.withValues(alpha: 0.08), 1.2);
          continue;
        }
        final m = matches;
        final faded =
            m != null && !m.contains(fromCode) && !m.contains(entry.key);
        final passedEdge = graph.byCode[fromCode]?.status == UiStatus.approved;
        _edge(
          canvas,
          from,
          to,
          (passedEdge ? passed : neutral).withValues(
            alpha: faded ? 0.08 : (passedEdge ? 0.55 : 0.4),
          ),
          1.6,
        );
      }
    }
    for (final (from, to, color) in highlighted) {
      _edge(canvas, from, to, color, 2.8, arrow: true);
    }
  }

  void _edge(
    Canvas canvas,
    Rect from,
    Rect to,
    Color color,
    double width, {
    bool arrow = false,
  }) {
    final Offset start;
    final Offset end;
    final Offset c1;
    final Offset c2;
    if ((to.center.dx - from.center.dx).abs() < 1) {
      // نفس العمود: قوس على الجنب
      final side = layout.rtl ? -1.0 : 1.0;
      start = layout.rtl ? from.centerLeft : from.centerRight;
      end = layout.rtl ? to.centerLeft : to.centerRight;
      c1 = start + Offset(56 * side, 0);
      c2 = end + Offset(56 * side, 0);
    } else {
      final forward = to.center.dx > from.center.dx;
      start = forward ? from.centerRight : from.centerLeft;
      end = forward ? to.centerLeft : to.centerRight;
      final dx = (end.dx - start.dx) * 0.5;
      c1 = start + Offset(dx, 0);
      c2 = end - Offset(dx, 0);
    }
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final paint = Paint()..color = color;
    canvas.drawCircle(start, arrow ? 3.5 : 2.5, paint);
    final dir = end - c2;
    final angle = dir.distance == 0 ? 0.0 : math.atan2(dir.dy, dir.dx);
    final len = arrow ? 9.0 : 6.0;
    final head = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - len * math.cos(angle - 0.45),
        end.dy - len * math.sin(angle - 0.45),
      )
      ..lineTo(
        end.dx - len * math.cos(angle + 0.45),
        end.dy - len * math.sin(angle + 0.45),
      )
      ..close();
    canvas.drawPath(head, paint);
  }

  @override
  bool shouldRepaint(_EdgesPainter old) =>
      old.layout != layout ||
      old.chain != chain ||
      old.matches != matches ||
      old.neutral != neutral ||
      old.before != before;
}

// ---------- شريط الأدوات والكروت ----------

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.leading,
    required this.legend,
    required this.onlyLinked,
    required this.onOnlyLinked,
    required this.onQuery,
    required this.onSearch,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFit,
  });

  final Widget? leading;
  final List<TreeLegendItem> legend;
  final bool onlyLinked;
  final ValueChanged<bool> onOnlyLinked;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onSearch;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mobile = context.isMobile;

    final search = SizedBox(
      width: mobile ? double.infinity : 280,
      child: TextField(
        key: const Key('tree-search'),
        onChanged: onQuery,
        onSubmitted: onSearch,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          isDense: true,
          hintText: context.l10n.treeSearchHint,
          prefixIcon: const Icon(Icons.search),
        ),
      ),
    );
    final zoom = Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        color: theme.colorScheme.surfaceContainerLowest,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.treeZoomOut,
            onPressed: onZoomOut,
            icon: const Icon(Icons.remove),
          ),
          IconButton(
            tooltip: context.l10n.treeFit,
            onPressed: onFit,
            icon: const Icon(Icons.fit_screen_outlined),
          ),
          IconButton(
            tooltip: context.l10n.treeZoomIn,
            onPressed: onZoomIn,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
    final linked = FilterChip(
      key: const Key('tree-only-linked'),
      label: Text(context.l10n.treeOnlyLinked),
      selected: onlyLinked,
      onSelected: onOnlyLinked,
    );

    final legendItems = [
      for (final item in legend) _LegendDot(item),
      _LegendLine(
        color: theme.colorScheme.primary,
        label: context.l10n.treeLegendBefore,
      ),
      _LegendLine(
        color: AppTheme.brandOrange,
        label: context.l10n.treeLegendAfter,
      ),
    ];

    if (mobile) {
      // الموبايل: سطر واحد للأدوات (التكبير بالصوابع)، والدليل سطر بيتحرك بالعرض
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 8)],
                Expanded(child: search),
                IconButton(
                  key: const Key('tree-only-linked'),
                  visualDensity: VisualDensity.compact,
                  tooltip: context.l10n.treeOnlyLinked,
                  isSelected: onlyLinked,
                  onPressed: () => onOnlyLinked(!onlyLinked),
                  icon: const Icon(Icons.filter_alt_outlined),
                  selectedIcon: const Icon(Icons.filter_alt),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: context.l10n.treeFit,
                  onPressed: onFit,
                  icon: const Icon(Icons.fit_screen_outlined),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (i, w) in legendItems.indexed) ...[
                    if (i > 0) const SizedBox(width: 14),
                    w,
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => constraints.maxWidth >= 1000
                ? Row(
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 12),
                      ],
                      // البحث بيصغر لو المساحة مش كفاية بدل ما الصف يخرج برا الشاشة
                      Flexible(child: search),
                      const SizedBox(width: 12),
                      linked,
                      const Spacer(),
                      zoom,
                    ],
                  )
                : Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [?leading, search, linked, zoom],
                  ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 16, runSpacing: 6, children: legendItems),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.item);

  final TreeLegendItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color =
        item.status?.color(context) ?? theme.colorScheme.outlineVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(item.label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}

class _LegendLine extends StatelessWidget {
  const _LegendLine({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 22,
        height: 3,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}

class _HintPill extends StatelessWidget {
  const _HintPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.inverseSurface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.touch_app_outlined,
              size: 16,
              color: theme.colorScheme.onInverseSurface,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onInverseSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    super.key,
    required this.course,
    required this.graph,
    required this.openLabel,
    required this.onOpen,
    required this.onClose,
    required this.onJump,
  });

  final TreeCourse course;
  final _TreeGraph graph;
  final String? openLabel;
  final ValueChanged<TreeCourse>? onOpen;
  final VoidCallback onClose;
  final ValueChanged<String> onJump;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final before = graph.prereqs[course.code] ?? const <String>[];
    final after = graph.unlocks[course.code] ?? const <String>[];
    final wide = !context.isMobile;

    Widget group(
      String label,
      List<String> codes,
      Color color,
      IconData icon,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (codes.isEmpty)
          Text('—', style: theme.textTheme.bodySmall)
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final code in codes)
                ActionChip(
                  key: Key('tree-jump-$code'),
                  visualDensity: VisualDensity.compact,
                  avatar: graph.byCode[code]?.status == null
                      ? null
                      : Icon(
                          graph.byCode[code]!.status!.icon,
                          size: 16,
                          color: graph.byCode[code]!.status!.color(context),
                        ),
                  label: Text(code, textDirection: TextDirection.ltr),
                  tooltip: graph.byCode[code]?.title,
                  onPressed: () => onJump(code),
                ),
            ],
          ),
      ],
    );

    final groups = [
      group(
        context.l10n.treeRequires,
        before,
        scheme.primary,
        Icons.arrow_circle_down_outlined,
      ),
      group(
        context.l10n.treeUnlocks,
        after,
        AppTheme.brandOrange,
        Icons.key_rounded,
      ),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 760,
        maxHeight: MediaQuery.sizeOf(context).height * 0.42,
      ),
      child: Card(
        key: const Key('tree-selection'),
        elevation: 6,
        shadowColor: scheme.shadow.withValues(alpha: 0.25),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.code,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontFamily: AppTheme.monoFontFamily,
                            fontSize: 12,
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(course.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          [
                            creditsLabel(course.credits),
                            if (course.statusLabel != null) course.statusLabel!,
                            planGroupLabel(course.year, course.term, null),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                course.status?.color(context) ??
                                scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onOpen != null && wide)
                    FilledButton.tonalIcon(
                      key: const Key('tree-open'),
                      onPressed: () => onOpen!(course),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: Text(openLabel ?? context.l10n.treeDetails),
                    ),
                  IconButton(
                    tooltip: context.l10n.close,
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: groups[0]),
                    const SizedBox(width: 20),
                    Expanded(child: groups[1]),
                  ],
                )
              else ...[
                groups[0],
                const SizedBox(height: 12),
                groups[1],
              ],
              if (onOpen != null && !wide) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonalIcon(
                    key: const Key('tree-open'),
                    onPressed: () => onOpen!(course),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(openLabel ?? context.l10n.treeDetails),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
