import 'package:flutter/material.dart';

import '../../core/theme/brand.dart';

import '../layout/breakpoints.dart';
import '../utils/formatters.dart';

/// جدول الخطة الدراسية: عمود لكل سنة (إعدادي، أولى تخصص، ...)،
/// وجوه كل عمود مواد الترم الأول وتحتها مواد الترم التاني.
///
/// - تابلت وديسكتوب: كل السنين جنب بعض (بـ scroll أفقي لو المساحة مش كفاية)
/// - موبايل: سنة واحدة في المرة، والتنقل بـ chips فوق
class StudyPlanGrid<T> extends StatefulWidget {
  const StudyPlanGrid({
    super.key,
    required this.items,
    required this.yearOf,
    required this.termOf,
    required this.creditsOf,
    required this.itemBuilder,
    this.header,
  });

  final List<T> items;

  /// 0 = إعدادي ... 4، أو null للمواد اللي ملهاش ترم محدد.
  final int? Function(T item) yearOf;
  final int? Function(T item) termOf;
  final int Function(T item) creditsOf;
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// بيتعرض فوق الجدول وبيتحرك معاه.
  final Widget? header;

  static const double columnWidth = 232;

  @override
  State<StudyPlanGrid<T>> createState() => _StudyPlanGridState<T>();
}

class _StudyPlanGridState<T> extends State<StudyPlanGrid<T>> {
  final _horizontal = ScrollController();
  int? _selectedYear;
  bool _picked = false;

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  /// السنين الموجودة بالترتيب، والمواد اللي ملهاش ترم في الآخر.
  List<int?> get _years {
    final years = {for (final item in widget.items) widget.yearOf(item)};
    return years.toList()..sort((a, b) => (a ?? 99).compareTo(b ?? 99));
  }

  List<T> _itemsOf(int? year, int? term) => [
    for (final item in widget.items)
      if (widget.yearOf(item) == year && widget.termOf(item) == term) item,
  ];

  int _credits(Iterable<T> items) =>
      items.fold(0, (sum, item) => sum + widget.creditsOf(item));

  @override
  Widget build(BuildContext context) {
    final years = _years;
    if (years.isEmpty) return widget.header ?? const SizedBox.shrink();

    if (context.isMobile) {
      final year = _picked && years.contains(_selectedYear)
          ? _selectedYear
          : years.first;
      return ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          ?widget.header,
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final y in years)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(planYearLabel(y)),
                      selected: y == year,
                      onSelected: (_) => setState(() {
                        _selectedYear = y;
                        _picked = true;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _yearBody(context, year),
            ),
          ),
        ],
      );
    }

    // الـ scroll الأفقي هو الخارجي عشان شريط التحريك يفضل ظاهر تحت الشاشة،
    // مش في آخر الجدول. والرأسي جواه.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?widget.header,
        Expanded(
          child: Scrollbar(
            controller: _horizontal,
            thumbVisibility: true,
            trackVisibility: true,
            child: SingleChildScrollView(
              key: const Key('plan-grid-columns'),
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final y in years)
                      Container(
                        width: StudyPlanGrid.columnWidth,
                        margin: const EdgeInsetsDirectional.only(end: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _YearHeader(
                              label: planYearLabel(y),
                              credits: _credits(
                                widget.items.where(
                                  (item) => widget.yearOf(item) == y,
                                ),
                              ),
                            ),
                            ..._yearBody(context, y),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _yearBody(BuildContext context, int? year) {
    final theme = Theme.of(context);
    return [
      for (final term in year == null ? const [null] : const [1, 2]) ...[
        if (year != null)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    planTermLabel(term),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  creditsLabel(_credits(_itemsOf(year, term))),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 10),
        for (final item in _itemsOf(year, term))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: widget.itemBuilder(context, item),
          ),
      ],
    ];
  }
}

class _YearHeader extends StatelessWidget {
  const _YearHeader({required this.label, required this.credits});

  final String label;
  final int credits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: ShapeDecoration(
        color: scheme.primaryContainer,
        shape: Brand.shape(),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          Text(
            creditsLabel(credits),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
