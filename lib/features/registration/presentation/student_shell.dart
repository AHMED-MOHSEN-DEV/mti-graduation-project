import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/registration_providers.dart';

/// الإطار الثابت لشاشات الطالب: الـ navigation + العنوان + تسجيل الخروج.
class StudentShell extends ConsumerWidget {
  const StudentShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _titles = ['الرئيسية', 'المواد المتاحة', 'طلب التسجيل', 'الخطة الدراسية'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(registrationProvider).value?.items.length ?? 0;

    return AdaptiveScaffold(
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        const AdaptiveDestination(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: 'الرئيسية',
        ),
        const AdaptiveDestination(
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          label: 'المواد',
        ),
        AdaptiveDestination(
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
          label: 'طلبي',
          badge: cartCount,
        ),
        const AdaptiveDestination(
          icon: Icons.account_tree_outlined,
          selectedIcon: Icons.account_tree,
          label: 'خطتي',
        ),
      ],
      actions: [
        const NotificationsBell(),
        const AccountBadge(),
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
