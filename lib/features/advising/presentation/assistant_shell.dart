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

/// الإطار الثابت لشاشة المعيد: طلبات التسجيل اللي الطلاب اختاروه يراجعها.
class AssistantShell extends ConsumerWidget {
  const AssistantShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingRequestsCountProvider);

    return AdaptiveScaffold(
      accent: roleColorFor(context, UserRole.assistant),
      sidebarHeader: const RoleSidebarHeader(),
      title: tr.registrationRequests,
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
