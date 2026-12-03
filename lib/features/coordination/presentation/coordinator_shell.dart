import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../auth/data/user_role.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/coordination_providers.dart';
import '../../../core/l10n/l10n.dart';

/// الإطار الثابت لشاشات منسق البرنامج.
class CoordinatorShell extends ConsumerWidget {
  const CoordinatorShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static List<String> get _titles => [tr.overview, tr.approvalRequests, tr.students, tr.sectionsAndCapacity, tr.warnings];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingApprovalsCountProvider);

    return AdaptiveScaffold(
      accent: roleColorFor(context, UserRole.coordinator),
      sidebarHeader: const RoleSidebarHeader(),
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        AdaptiveDestination(
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
          label: context.l10n.overview,
        ),
        AdaptiveDestination(
          icon: Icons.verified_outlined,
          selectedIcon: Icons.verified,
          label: context.l10n.approvals,
          badge: pending,
        ),
        AdaptiveDestination(
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          label: context.l10n.students,
        ),
        AdaptiveDestination(
          icon: Icons.view_list_outlined,
          selectedIcon: Icons.view_list,
          label: context.l10n.sections,
        ),
        AdaptiveDestination(
          icon: Icons.report_gmailerrorred_outlined,
          selectedIcon: Icons.report_gmailerrorred,
          label: context.l10n.warnings,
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
