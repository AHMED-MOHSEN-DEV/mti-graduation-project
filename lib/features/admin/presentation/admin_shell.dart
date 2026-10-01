import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/data/user_role.dart';
import '../../auth/providers/auth_providers.dart';

/// تبويب في شاشات الأدمن. [branch] هو ترتيبه في `_adminRoutes` في الـ router.
class _AdminTab {
  const _AdminTab(this.branch, this.title, this.destination);

  final int branch;
  final String title;
  final AdaptiveDestination destination;
}

const _prerequisites = _AdminTab(
  0,
  'المتطلبات السابقة',
  AdaptiveDestination(
    icon: Icons.account_tree_outlined,
    selectedIcon: Icons.account_tree,
    label: 'المتطلبات',
  ),
);

const _grades = _AdminTab(
  1,
  'درجات الطلاب',
  AdaptiveDestination(
    icon: Icons.grading_outlined,
    selectedIcon: Icons.grading,
    label: 'الدرجات',
  ),
);

const _accounts = _AdminTab(
  2,
  'الحسابات',
  AdaptiveDestination(
    icon: Icons.manage_accounts_outlined,
    selectedIcon: Icons.manage_accounts,
    label: 'الحسابات',
  ),
);

const _regulations = _AdminTab(
  3,
  'اللوائح والخطط',
  AdaptiveDestination(
    icon: Icons.gavel_outlined,
    selectedIcon: Icons.gavel,
    label: 'اللوائح',
  ),
);

const _data = _AdminTab(
  4,
  'نقل البيانات',
  AdaptiveDestination(
    icon: Icons.swap_horiz_outlined,
    selectedIcon: Icons.swap_horiz,
    label: 'البيانات',
  ),
);

/// نفس شاشة المتطلبات، لكن مسئول النظام بيضيف ويعدّل المواد منها كمان.
const _courses = _AdminTab(
  0,
  'المواد والمتطلبات',
  AdaptiveDestination(
    icon: Icons.account_tree_outlined,
    selectedIcon: Icons.account_tree,
    label: 'المواد',
  ),
);

/// الأدمن بيشوف المتطلبات والدرجات، ومسئول النظام بيشوف كل ده وزيادة.
const _adminTabs = [_prerequisites, _grades];
const _managerTabs = [_accounts, _regulations, _courses, _grades, _data];

/// الإطار الثابت لشاشات الأدمن ومسئول النظام: الـ navigation + العنوان + تسجيل الخروج.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isManager = ref.watch(userRoleProvider).value == UserRole.systemManager;
    final tabs = isManager ? _managerTabs : _adminTabs;
    final index = tabs.indexWhere((t) => t.branch == navigationShell.currentIndex);
    final current = tabs[index < 0 ? 0 : index];

    return AdaptiveScaffold(
      title: current.title,
      selectedIndex: index < 0 ? 0 : index,
      onDestinationSelected: (i) => navigationShell.goBranch(
        tabs[i].branch,
        initialLocation: tabs[i].branch == navigationShell.currentIndex,
      ),
      destinations: [for (final t in tabs) t.destination],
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
