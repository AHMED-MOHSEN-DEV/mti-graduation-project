import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../auth/providers/auth_providers.dart';

/// الإطار الثابت لشاشات عضو هيئة التدريس: الشعب والجدول.
class InstructorShell extends ConsumerWidget {
  const InstructorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _titles = ['شعبي', 'الجدول الأسبوعي'];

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
          icon: Icons.school_outlined,
          selectedIcon: Icons.school,
          label: 'شعبي',
        ),
        AdaptiveDestination(
          icon: Icons.calendar_view_week_outlined,
          selectedIcon: Icons.calendar_view_week,
          label: 'الجدول',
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
