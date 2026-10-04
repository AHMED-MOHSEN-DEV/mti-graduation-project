import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/coordination_providers.dart';

/// الإطار الثابت لشاشات منسق البرنامج.
class CoordinatorShell extends ConsumerWidget {
  const CoordinatorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _titles = ['نظرة عامة', 'طلبات الاعتماد', 'الطلاب', 'الشعب والسعة', 'الإنذارات'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingApprovalsCountProvider);

    return AdaptiveScaffold(
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        const AdaptiveDestination(
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
          label: 'نظرة عامة',
        ),
        AdaptiveDestination(
          icon: Icons.verified_outlined,
          selectedIcon: Icons.verified,
          label: 'الاعتماد',
          badge: pending,
        ),
        const AdaptiveDestination(
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          label: 'الطلاب',
        ),
        const AdaptiveDestination(
          icon: Icons.view_list_outlined,
          selectedIcon: Icons.view_list,
          label: 'الشعب',
        ),
        const AdaptiveDestination(
          icon: Icons.report_gmailerrorred_outlined,
          selectedIcon: Icons.report_gmailerrorred,
          label: 'الإنذارات',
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
