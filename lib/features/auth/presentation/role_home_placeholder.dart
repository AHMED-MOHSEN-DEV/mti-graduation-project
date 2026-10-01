import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/adaptive_scaffold.dart';
import '../data/user_role.dart';
import '../providers/auth_providers.dart';

/// Home مؤقتة لكل دور؛ هتتبدل بشاشات حقيقية في المراحل الجاية.
class RoleHomePlaceholder extends ConsumerWidget {
  const RoleHomePlaceholder({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'الرئيسية — ${role.labelAr}',
      actions: [
        IconButton(
          tooltip: 'تسجيل الخروج',
          icon: const Icon(Icons.logout),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction,
                  size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text('مرحبًا بك، ${role.labelAr}',
                  style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('هذه الصفحة قيد الإنشاء'),
            ],
          ),
        ),
      ),
    );
  }
}
