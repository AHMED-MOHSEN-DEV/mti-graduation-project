import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../auth/data/user_role.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/registration_providers.dart';
import '../../../core/l10n/l10n.dart';

/// الإطار الثابت لشاشات الطالب: الـ navigation + العنوان + تسجيل الخروج.
class StudentShell extends ConsumerWidget {
  const StudentShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static List<String> get _titles => [tr.home, tr.availableCourses, tr.registrationRequest, tr.studyPlan];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(registrationProvider).value?.items.length ?? 0;

    return AdaptiveScaffold(
      accent: roleColorFor(context, UserRole.student),
      sidebarHeader: const RoleSidebarHeader(),
      title: _titles[navigationShell.currentIndex],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: [
        AdaptiveDestination(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: context.l10n.home,
        ),
        AdaptiveDestination(
          icon: Icons.menu_book_outlined,
          selectedIcon: Icons.menu_book,
          label: context.l10n.courses,
        ),
        AdaptiveDestination(
          icon: Icons.assignment_outlined,
          selectedIcon: Icons.assignment,
          label: context.l10n.myRequest,
          badge: cartCount,
        ),
        AdaptiveDestination(
          icon: Icons.account_tree_outlined,
          selectedIcon: Icons.account_tree,
          label: context.l10n.myPlan,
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
