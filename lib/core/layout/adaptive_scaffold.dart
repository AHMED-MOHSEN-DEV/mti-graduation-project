import 'package:flutter/material.dart';

import '../theme/brand.dart';
import 'breakpoints.dart';
import '../../core/l10n/l10n.dart';

class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge = 0,
    this.startsGroup = false,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  /// عدد بيظهر فوق الأيقونة (زي عدد المواد مختارة). 0 = مفيش.
  final int badge;

  /// أول تبويب في مجموعة جديدة: بيتساب قبله مسافة على الجنب عشان المجموعات تبان منفصلة.
  final bool startsGroup;

  Widget _icon(bool selected) {
    final child = Icon(selected ? selectedIcon ?? icon : icon);
    return badge > 0 ? Badge.count(count: badge, child: child) : child;
  }
}

/// الـ layout الموحد لكل الشاشات:
/// - موبايل: `NavigationBar` تحت
/// - تابلت: `NavigationRail` على الجنب
/// - ديسكتوب: `NavigationRail` ممددة، والمحتوى في النص بأقصى عرض
///
/// لو الـ destinations أقل من 2 مفيش navigation خالص.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.title,
    required this.body,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.actions,
    this.floatingActionButton,
    this.accent,
    this.sidebarHeader,
  });

  final String title;
  final Widget body;
  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  /// لون الدور: شريط رفيع تحت شريط العنوان في كل الشاشات، عشان تعرف انت داخل بأنهي حساب.
  final Color? accent;

  /// كارت فوق التبويبات على الديسكتوب (دور الحساب واسمه وشغله).
  final Widget? sidebarHeader;

  PreferredSizeWidget? get _accentStrip => accent == null
      ? null
      : PreferredSize(
          preferredSize: const Size.fromHeight(3),
          // خط الدور تحت شريط العنوان: لون الدور وبعده نقطة الختم
          child: SizedBox(
            height: 3,
            width: double.infinity,
            child: Row(
              children: [
                Expanded(child: ColoredBox(color: accent!)),
                const SizedBox(width: 3),
                SizedBox(
                  width: 24,
                  child: ColoredBox(color: BrandPalette.light.seal),
                ),
              ],
            ),
          ),
        );

  bool get _hasNavigation => destinations.length >= 2;

  /// أقصى عدد عناصر في الـ NavigationBar (Material بتوصي بـ 5).
  static const _maxBarItems = 5;

  /// الصفحة اللي بتعرض التبويبات اللي مش ظاهرة تحت.
  Future<void> _showMore(BuildContext context, int from) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (var i = from; i < destinations.length; i++)
                ListTile(
                  selected: i == selectedIndex,
                  leading: destinations[i]._icon(i == selectedIndex),
                  title: Text(destinations[i].label),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onDestinationSelected?.call(i);
                  },
                ),
            ],
          ),
        ),
      );

  /// على الموبايل أزرار الشريط العلوي أضيق شوية عشان تكفي (لغة + إشعارات + حساب + خروج).
  static List<Widget>? _compact(List<Widget>? actions) => actions == null
      ? null
      : [
          IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                visualDensity: VisualDensity.compact,
                minimumSize: const Size(40, 40),
                padding: const EdgeInsets.all(8),
              ),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: actions),
          ),
        ];

  @override
  Widget build(BuildContext context) {
    final size = context.screenSize;
    final content = _constrained(body);

    if (!_hasNavigation || size == ScreenSize.mobile) {
      // أكتر من 5 تبويبات مبتتحطش كلها تحت: أول 4 + "المزيد" بيفتح الباقي
      final overflow = destinations.length > _maxBarItems;
      final inBar = overflow
          ? destinations.take(_maxBarItems - 1).toList()
          : destinations;
      final moreIndex = inBar.length;

      return Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: _compact(actions),
          bottom: _accentStrip,
        ),
        body: SafeArea(child: content),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: _hasNavigation
            ? NavigationBar(
                selectedIndex: overflow && selectedIndex >= moreIndex
                    ? moreIndex
                    : selectedIndex,
                onDestinationSelected: (i) => overflow && i == moreIndex
                    ? _showMore(context, moreIndex)
                    : onDestinationSelected?.call(i),
                destinations: [
                  for (final d in inBar)
                    NavigationDestination(
                      icon: d._icon(false),
                      selectedIcon: d._icon(true),
                      label: d.label,
                    ),
                  if (overflow)
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: destinations
                            .skip(moreIndex)
                            .any((d) => d.badge > 0),
                        child: const Icon(Icons.more_horiz),
                      ),
                      label: context.l10n.more,
                    ),
                ],
              )
            : null,
      );
    }

    final extended = size == ScreenSize.desktop;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        bottom: _accentStrip,
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Row(
          children: [
            // الشريط الجانبي بالحبر الغامق ونقشة الخاتم: كارت الحساب ثابت فوق،
            // والـ rail تحته بيتحرك رأسيًا لو التبويبات أكتر من طول الشاشة
            _InkSidebar(
              child: Column(
                children: [
                  if (extended && sidebarHeader != null)
                    sidebarHeader!
                  else
                    const Padding(
                      padding: EdgeInsets.only(top: 16, bottom: 8),
                      child: BrandMark(size: 28),
                    ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: NavigationRail(
                              extended: extended,
                              labelType: extended
                                  ? NavigationRailLabelType.none
                                  : NavigationRailLabelType.all,
                              selectedIndex: selectedIndex,
                              onDestinationSelected: onDestinationSelected,
                              destinations: [
                                for (final d in destinations)
                                  NavigationRailDestination(
                                    padding: d.startsGroup
                                        ? const EdgeInsets.only(top: 24)
                                        : const EdgeInsets.symmetric(
                                            vertical: 2,
                                          ),
                                    icon: d._icon(false),
                                    selectedIcon: d._icon(true),
                                    label: Text(d.label),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget _constrained(Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: Breakpoints.maxContentWidth),
      child: child,
    ),
  );
}

/// الشريط الجانبي: حبر غامق عليه نقشة الخاتم بشفافية خفيفة، وخط الختم على حافته.
class _InkSidebar extends StatelessWidget {
  const _InkSidebar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: brand.inkDeep,
        border: BorderDirectional(end: BorderSide(color: brand.seal, width: 2)),
      ),
      child: CustomPaint(
        painter: KhatamPattern(
          color: brand.onInk.withValues(alpha: brand.patternOpacity),
        ),
        child: child,
      ),
    );
  }
}
