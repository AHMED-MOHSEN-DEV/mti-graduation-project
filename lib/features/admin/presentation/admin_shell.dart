import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/data/user_role.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../auth/providers/auth_providers.dart';
import '../../coordination/providers/coordination_providers.dart';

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

const _overview = _AdminTab(
  5,
  'نظرة عامة',
  AdaptiveDestination(
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    label: 'نظرة عامة',
  ),
);

const _approvals = _AdminTab(
  6,
  'طلبات الاعتماد',
  AdaptiveDestination(
    icon: Icons.verified_outlined,
    selectedIcon: Icons.verified,
    label: 'الاعتماد',
  ),
);

const _semesters = _AdminTab(
  7,
  'الفصول الدراسية',
  AdaptiveDestination(
    icon: Icons.event_outlined,
    selectedIcon: Icons.event,
    label: 'الفصول',
  ),
);

const _sections = _AdminTab(
  8,
  'الشعب',
  AdaptiveDestination(
    icon: Icons.view_list_outlined,
    selectedIcon: Icons.view_list,
    label: 'الشعب',
  ),
);

const _warnings = _AdminTab(
  9,
  'الإنذارات الأكاديمية',
  AdaptiveDestination(
    icon: Icons.report_gmailerrorred_outlined,
    selectedIcon: Icons.report_gmailerrorred,
    label: 'الإنذارات',
  ),
);

/// الأدمن بيشوف العمليات اليومية (الاعتماد، الفصول، الشعب، الإنذارات) والمتطلبات والدرجات،
/// ومسئول النظام بيشوف كل ده وزيادة (الحسابات، اللوائح، نقل البيانات).
const _adminTabs = [_overview, _approvals, _semesters, _sections, _warnings, _prerequisites, _grades];
const _managerTabs = [
  _overview, _approvals, _semesters, _sections, _warnings,
  _accounts, _regulations, _courses, _grades, _data,
];

/// الإطار الثابت لشاشات الأدمن ومسئول النظام: الـ navigation + العنوان + تسجيل الخروج.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isManager = ref.watch(userRoleProvider).value == UserRole.systemManager;
    final tabs = isManager ? _managerTabs : _adminTabs;
    final pending = ref.watch(pendingApprovalsCountProvider);
    final index = tabs.indexWhere((t) => t.branch == navigationShell.currentIndex);
    final current = tabs[index < 0 ? 0 : index];

    return AdaptiveScaffold(
      title: current.title,
      selectedIndex: index < 0 ? 0 : index,
      onDestinationSelected: (i) => navigationShell.goBranch(
        tabs[i].branch,
        initialLocation: tabs[i].branch == navigationShell.currentIndex,
      ),
      destinations: [
        for (final t in tabs)
          t.branch == _approvals.branch
              ? AdaptiveDestination(
                  icon: t.destination.icon,
                  selectedIcon: t.destination.selectedIcon,
                  label: t.destination.label,
                  badge: pending,
                )
              : t.destination,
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
