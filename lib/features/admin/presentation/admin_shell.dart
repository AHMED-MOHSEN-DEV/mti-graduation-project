import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/providers/auth_providers.dart';

/// الإطار الثابت لشاشات الأدمن: الـ navigation + العنوان + تسجيل الخروج.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _titles = ['المتطلبات السابقة', 'درجات الطلاب'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdaptiveScaffold(
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: const [
        AdaptiveDestination(
          icon: Icons.account_tree_outlined,
          selectedIcon: Icons.account_tree,
          label: 'المتطلبات',
        ),
        AdaptiveDestination(
          icon: Icons.grading_outlined,
          selectedIcon: Icons.grading,
          label: 'الدرجات',
        ),
      ],
      actions: [
        IconButton(
          tooltip: 'تسجيل الخروج',
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
      body: navigationShell,
    );
  }
}
