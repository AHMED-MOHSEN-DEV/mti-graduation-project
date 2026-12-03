import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../auth/data/user_role.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/providers/auth_providers.dart';
import '../../../core/l10n/l10n.dart';

/// الإطار الثابت لشاشات عضو هيئة التدريس: الشعب والجدول.
class InstructorShell extends ConsumerWidget {
  const InstructorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static List<String> get _titles => [tr.mySections, tr.weeklySchedule];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdaptiveScaffold(
      accent: roleColorFor(context, UserRole.instructor),
      sidebarHeader: const RoleSidebarHeader(),
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        AdaptiveDestination(
          icon: Icons.school_outlined,
          selectedIcon: Icons.school,
          label: context.l10n.mySections,
        ),
        AdaptiveDestination(
          icon: Icons.calendar_view_week_outlined,
          selectedIcon: Icons.calendar_view_week,
          label: context.l10n.schedule,
        ),
      ],
      actions: [
        const LanguageButton(),
        const NotificationsBell(),
        const AccountBadge(),
        IconButton(
          tooltip: context.l10n.signOut,
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
      body: navigationShell,
    );
  }
}
