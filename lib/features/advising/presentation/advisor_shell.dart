import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../auth/data/user_role.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/advising_providers.dart';
import '../../../core/l10n/l10n.dart';

/// الإطار الثابت لشاشات المرشد الأكاديمي (الدكتور): الطلبات وطلابي، وشعبه اللي بيدرّسها وجدوله.
class AdvisorShell extends ConsumerWidget {
  const AdvisorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static List<String> get _titles => [
    tr.registrationRequests,
    tr.myStudents,
    tr.mySections,
    tr.weeklySchedule,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRequestsCountProvider);

    return AdaptiveScaffold(
      accent: roleColorFor(context, UserRole.advisor),
      sidebarHeader: const RoleSidebarHeader(),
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
          label: context.l10n.requests,
          badge: pending,
        ),
        AdaptiveDestination(
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          label: context.l10n.myStudents,
        ),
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
