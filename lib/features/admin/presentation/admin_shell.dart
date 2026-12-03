import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../../auth/data/user_role.dart';
import '../../auth/presentation/widgets/account_badge.dart';
import '../../notifications/presentation/notifications_bell.dart';
import '../../../core/widgets/language_button.dart';
import '../../auth/providers/auth_providers.dart';
import '../../coordination/providers/coordination_providers.dart';
import '../../../core/l10n/l10n.dart';

/// تبويب في شاشات الأدمن. [branch] هو ترتيبه في `_adminRoutes` في الـ router.
class _AdminTab {
  const _AdminTab(this.branch, this.title, this.destination);

  final int branch;
  final String title;
  final AdaptiveDestination destination;
}

_AdminTab get _grades => _AdminTab(
  1,
  tr.studentGrades,
  AdaptiveDestination(
    icon: Icons.grading_outlined,
    selectedIcon: Icons.grading,
    label: tr.grades,
  ),
);

_AdminTab get _accounts => _AdminTab(
  2,
  tr.accounts,
  AdaptiveDestination(
    icon: Icons.manage_accounts_outlined,
    selectedIcon: Icons.manage_accounts,
    label: tr.accounts,
  ),
);

_AdminTab get _regulations => _AdminTab(
  3,
  tr.regulationsAndPlans,
  AdaptiveDestination(
    icon: Icons.gavel_outlined,
    selectedIcon: Icons.gavel,
    label: tr.regulations,
  ),
);

_AdminTab get _data => _AdminTab(
  4,
  tr.dataTransfer,
  AdaptiveDestination(
    icon: Icons.swap_horiz_outlined,
    selectedIcon: Icons.swap_horiz,
    label: tr.data,
  ),
);

/// نفس شاشة المتطلبات، لكن مسئول النظام بيضيف ويعدّل المواد منها كمان.
_AdminTab get _courses => _AdminTab(
  0,
  tr.coursesAndPrerequisites,
  AdaptiveDestination(
    icon: Icons.account_tree_outlined,
    selectedIcon: Icons.account_tree,
    label: tr.courses,
  ),
);

_AdminTab get _overview => _AdminTab(
  5,
  tr.overview,
  AdaptiveDestination(
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    label: tr.overview,
  ),
);

_AdminTab get _approvals => _AdminTab(
  6,
  tr.approvalRequests,
  AdaptiveDestination(
    icon: Icons.verified_outlined,
    selectedIcon: Icons.verified,
    label: tr.approvals,
  ),
);

_AdminTab get _semesters => _AdminTab(
  7,
  tr.academicSemesters,
  AdaptiveDestination(
    icon: Icons.event_outlined,
    selectedIcon: Icons.event,
    label: tr.semesters,
  ),
);

_AdminTab get _sections => _AdminTab(
  8,
  tr.sections,
  AdaptiveDestination(
    icon: Icons.view_list_outlined,
    selectedIcon: Icons.view_list,
    label: tr.sections,
  ),
);

_AdminTab get _warnings => _AdminTab(
  9,
  tr.academicWarnings,
  AdaptiveDestination(
    icon: Icons.report_gmailerrorred_outlined,
    selectedIcon: Icons.report_gmailerrorred,
    label: tr.warnings,
  ),
);

/// الأدمن: العمليات اليومية (الاعتماد، الفصول، الشعب، الإنذارات، الدرجات) واللوائح والمواد.
/// مسئول النظام: الحسابات ونقل البيانات واللوائح والمواد بس، من غير الاعتماد والدرجات.
List<_AdminTab> get _adminTabs => [
  _overview,
  _approvals,
  _semesters,
  _sections,
  _warnings,
  _regulations,
  _courses,
  _grades,
];
List<_AdminTab> get _managerTabs => [_accounts, _data, _regulations, _courses];

/// الإطار الثابت لشاشات الأدمن ومسئول النظام: الـ navigation + العنوان + تسجيل الخروج.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isManager =
        ref.watch(userRoleProvider).value == UserRole.systemManager;
    final tabs = isManager ? _managerTabs : _adminTabs;
    // مسئول النظام مبيعتمدش طلبات، فمفيش عداد ليه
    final pending = isManager ? 0 : ref.watch(pendingApprovalsCountProvider);
    final index = tabs.indexWhere(
      (t) => t.branch == navigationShell.currentIndex,
    );
    final current = tabs[index < 0 ? 0 : index];

    return AdaptiveScaffold(
      accent: roleColorFor(
        context,
        isManager ? UserRole.systemManager : UserRole.admin,
      ),
      sidebarHeader: const RoleSidebarHeader(),
      title: current.title,
      selectedIndex: index < 0 ? 0 : index,
      onDestinationSelected: (i) => navigationShell.goBranch(
        tabs[i].branch,
        initialLocation: tabs[i].branch == navigationShell.currentIndex,
      ),
      destinations: [
        for (final t in tabs)
          AdaptiveDestination(
            icon: t.destination.icon,
            selectedIcon: t.destination.selectedIcon,
            label: t.destination.label,
            badge: t.branch == _approvals.branch ? pending : 0,
            // اللوائح والمواد مجموعة لوحدها بعد العمليات اليومية (أو بعد إدارة النظام)
            startsGroup: t.branch == _regulations.branch,
          ),
      ],
      actions: [
        const LanguageButton(),
        const NotificationsBell(),
        const AccountBadge(),
        IconButton(
          tooltip: tr.signOut,
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
      body: navigationShell,
    );
  }
}
