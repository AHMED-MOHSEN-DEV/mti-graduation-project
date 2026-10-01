import 'package:flutter/material.dart';

import 'breakpoints.dart';

class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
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
  });

  final String title;
  final Widget body;
  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  bool get _hasNavigation => destinations.length >= 2;

  @override
  Widget build(BuildContext context) {
    final size = context.screenSize;
    final content = _constrained(body);

    if (!_hasNavigation || size == ScreenSize.mobile) {
      return Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: SafeArea(child: content),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: _hasNavigation
            ? NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: [
                  for (final d in destinations)
                    NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon ?? d.icon),
                      label: d.label,
                    ),
                ],
              )
            : null,
      );
    }

    final extended = size == ScreenSize.desktop;
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: extended,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon ?? d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }

  Widget _constrained(Widget child) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Breakpoints.maxContentWidth),
          child: child,
        ),
      );
}
