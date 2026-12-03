import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/breakpoints.dart';
import '../../../../core/l10n/l10n.dart';
import '../../data/user_role.dart';
import '../../providers/auth_providers.dart';

/// لون وأيقونة كل دور، عشان تعرف انت داخل بأنهي حساب من أول نظرة.
extension UserRoleStyle on UserRole {
  IconData get icon => switch (this) {
        UserRole.student => Icons.school_outlined,
        UserRole.advisor => Icons.supervisor_account_outlined,
        UserRole.coordinator => Icons.verified_user_outlined,
        UserRole.admin => Icons.admin_panel_settings_outlined,
        UserRole.instructor => Icons.co_present_outlined,
        UserRole.systemManager => Icons.build_circle_outlined,
      };

  Color get color => switch (this) {
        UserRole.student => const Color(0xFF1565C0),
        UserRole.advisor => const Color(0xFF00796B),
        UserRole.coordinator => const Color(0xFF6A1B9A),
        UserRole.admin => const Color(0xFFE65100),
        UserRole.instructor => const Color(0xFF2E7D32),
        UserRole.systemManager => const Color(0xFFC62828),
      };
}

/// دور الحساب المفتوح واسم صاحبه في شريط العنوان.
/// على الشاشات العريضة الاسم بيظهر جنب الدور، وعلى الموبايل بيظهر بالضغط المطوّل.
class AccountBadge extends ConsumerWidget {
  const AccountBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider).value;
    if (role == null) return const SizedBox.shrink();

    final name = ref.watch(currentUserNameProvider).value;
    final scope = ref.watch(accountScopeProvider).value;
    final theme = Theme.of(context);
    // الدور بلونه الغامق في النهاري، والفاتح في الليلي عشان يتقري
    final color = theme.brightness == Brightness.dark
        ? Color.lerp(role.color, Colors.white, 0.55)!
        : role.color;
    final wide = !context.isMobile;

    return Tooltip(
      message: [
        role.labelAr,
        if (name != null && name.isNotEmpty) name,
        // الطالب برنامجه، والمنسق نطاقه؛ الأدمن ومسئول النظام عندهم الكل فمش بنكرره
        if (scope != null && !scope.all && scope.programs.isNotEmpty) scope.summary,
      ].join(' · '),
      child: Container(
        key: const Key('account-badge'),
        margin: const EdgeInsetsDirectional.only(end: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(role.icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              role.labelAr,
              key: const Key('account-role'),
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
            if (wide && name != null && name.isNotEmpty) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  name,
                  key: const Key('account-name'),
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// شغل كل دور في سطر واحد، عشان تعرف انت فين ومطلوب منك إيه.
extension UserRoleDescription on UserRole {
  String get description => switch (this) {
        UserRole.student => tr.roleDescStudent,
        UserRole.advisor => tr.roleDescAdvisor,
        UserRole.coordinator => tr.roleDescCoordinator,
        UserRole.admin => tr.roleDescAdmin,
        UserRole.instructor => tr.roleDescInstructor,
        UserRole.systemManager => tr.roleDescSystemManager,
      };
}

/// لون الدور زي ما بيتعرض فوق خلفية التطبيق (أفتح في الليلي عشان يتقري).
Color roleColorFor(BuildContext context, UserRole role) =>
    Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(role.color, Colors.white, 0.55)!
        : role.color;

/// كارت الحساب فوق التبويبات على الديسكتوب: الدور بلونه، واسم صاحب الحساب، وشغل الدور.
class RoleSidebarHeader extends ConsumerWidget {
  const RoleSidebarHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider).value;
    if (role == null) return const SizedBox.shrink();
    final name = ref.watch(currentUserNameProvider).value;
    final theme = Theme.of(context);
    final color = roleColorFor(context, role);

    return Container(
      key: const Key('role-sidebar-header'),
      width: 232,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: BorderDirectional(start: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: color.withValues(alpha: 0.18),
                child: Icon(role.icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.youAreSignedInAs,
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    Text(role.labelAr,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(color: color, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
          if (name != null && name.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(name, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 4),
          Text(role.description,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
