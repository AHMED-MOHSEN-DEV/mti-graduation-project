import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/layout/breakpoints.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../data/user_role.dart';
import '../../providers/auth_providers.dart';
import 'change_password_dialog.dart';

/// لون وأيقونة كل دور، عشان تعرف انت داخل بأنهي حساب من أول نظرة.
extension UserRoleStyle on UserRole {
  IconData get icon => switch (this) {
    UserRole.student => Icons.school_outlined,
    UserRole.advisor => Icons.supervisor_account_outlined,
    UserRole.coordinator => Icons.verified_user_outlined,
    UserRole.admin => Icons.admin_panel_settings_outlined,
    UserRole.assistant => Icons.fact_check_outlined,
    UserRole.systemManager => Icons.build_circle_outlined,
  };

  Color get color => switch (this) {
    // ألوان الأدوار من نفس عيلة ألوان الهوية (حبر، فيروزي، بنفسجي، ختم، أخضر، أحمر طوبي)
    UserRole.student => const Color(0xFF2A5BB0),
    UserRole.advisor => const Color(0xFF2D6B66),
    UserRole.coordinator => const Color(0xFF6B3F8F),
    UserRole.admin => const Color(0xFFA94E08),
    UserRole.assistant => const Color(0xFF2F7A4C),
    UserRole.systemManager => const Color(0xFFA12A2A),
  };
}

/// دور الحساب المفتوح واسم صاحبه في شريط العنوان.
/// على الشاشات العريضة الاسم بيظهر جنب الدور، وعلى الموبايل بيظهر بالضغط المطوّل.
/// الضغط عليه بيفتح قايمة الحساب (تغيير كلمة السر).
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

    final badge = Tooltip(
      message: [
        role.labelAr,
        if (name != null && name.isNotEmpty) name,
        // الطالب برنامجه، والمنسق نطاقه؛ الأدمن ومسئول النظام عندهم الكل فمش بنكرره
        if (scope != null && !scope.all && scope.programs.isNotEmpty)
          scope.summary,
      ].join(' · '),
      child: Container(
        key: const Key('account-badge'),
        margin: const EdgeInsetsDirectional.only(end: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: Brand.tint(color, size: Brand.cutSmall),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(role.icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              role.labelAr,
              key: const Key('account-role'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (wide && name != null && name.isNotEmpty) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  name,
                  key: const Key('account-name'),
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: const Key('menu-change-password'),
          leadingIcon: const Icon(Icons.password_outlined),
          onPressed: () async {
            final changed = await showChangePasswordDialog(context);
            if (changed && context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(context.l10n.passwordChanged)));
            }
          },
          child: Text(tr.changePassword),
        ),
      ],
      builder: (context, controller, _) => InkWell(
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        child: badge,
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
    UserRole.assistant => tr.roleDescAssistant,
    UserRole.systemManager => tr.roleDescSystemManager,
  };
}

/// لون الدور زي ما بيتعرض فوق خلفية التطبيق (أفتح في الليلي عشان يتقري).
Color roleColorFor(BuildContext context, UserRole role) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(role.color, Colors.white, 0.55)!
    : role.color;

/// رأس الشريط الجانبي (فوق الحبر الغامق): علامة التطبيق، ثم الدور بلونه واسم صاحب الحساب وشغله.
class RoleSidebarHeader extends ConsumerWidget {
  const RoleSidebarHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(userRoleProvider).value;
    if (role == null) return const SizedBox.shrink();
    final name = ref.watch(currentUserNameProvider).value;
    final theme = Theme.of(context);
    final brand = context.brand;
    // لون الدور فاتح شوية عشان يتقري فوق الحبر
    final color = Color.lerp(role.color, Colors.white, 0.5)!;
    final soft = brand.onInk.withValues(alpha: 0.68);

    return Container(
      key: const Key('role-sidebar-header'),
      width: 240,
      padding: const EdgeInsets.fromLTRB(
        Brand.space4,
        Brand.space5,
        Brand.space4,
        Brand.space4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(size: 30),
              const SizedBox(width: Brand.space3),
              Expanded(
                child: Text(
                  tr.courseRegistrationSystem,
                  maxLines: 2,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: brand.onInk,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Brand.space4),
          Container(
            padding: const EdgeInsets.all(Brand.space3),
            decoration: ShapeDecoration(
              color: brand.onInk.withValues(alpha: 0.06),
              shape: Brand.shape(
                side: BorderSide(color: brand.onInk.withValues(alpha: 0.14)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr.youAreSignedInAs,
                  style: theme.textTheme.labelSmall?.copyWith(color: soft),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(role.icon, color: color, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        role.labelAr,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (name != null && name.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: brand.onInk,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  role.description,
                  style: theme.textTheme.bodySmall?.copyWith(color: soft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
