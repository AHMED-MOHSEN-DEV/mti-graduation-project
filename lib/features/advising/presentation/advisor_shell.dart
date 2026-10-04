import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/advising_providers.dart';

/// الإطار الثابت لشاشات المرشد الأكاديمي: الطلبات وطلابي.
class AdvisorShell extends ConsumerWidget {
  const AdvisorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _titles = ['طلبات التسجيل', 'طلابي'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRequestsCountProvider);

    return AdaptiveScaffold(
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        AdaptiveDestination(
          icon: Icons.inbox_outlined,
          selectedIcon: Icons.inbox,
          label: 'الطلبات',
          badge: pending,
        ),
        const AdaptiveDestination(
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          label: 'طلابي',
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
