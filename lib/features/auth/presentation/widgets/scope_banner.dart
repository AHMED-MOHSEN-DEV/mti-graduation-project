import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/status_style.dart';
import '../../providers/auth_providers.dart';

/// سطر في أول شاشات الموظفين بيقول الحساب شغال على أنهي برامج ولوائح
/// (المنسق ممكن يكون مقيد ببرنامج واحد، والأدمن ومسئول النظام بيشوفوا الكل).
class ScopeBanner extends ConsumerWidget {
  const ScopeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(accountScopeProvider).value;
    if (scope == null || (!scope.all && scope.programs.isEmpty)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        key: const Key('scope-banner'),
        children: [
          Icon(Icons.account_tree_outlined,
              size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'نطاق العمل: ${scope.summary}',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// برنامج الطالب ولائحته في الصفحة الرئيسية، وتنبيه لو اللائحة لسه مسودة
/// (مسئول النظام هو اللي بيقرر إمتى تظهر للطلاب).
class StudentProgramNotice extends ConsumerWidget {
  const StudentProgramNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final program = ref.watch(accountScopeProvider).value?.programs.firstOrNull;
    if (program == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${program.name} · ${program.regulationName}',
            key: const Key('student-program'),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          if (!program.published) ...[
            const SizedBox(height: 12),
            Card(
              key: const Key('regulation-notice'),
              color: UiStatus.pending.color(context).withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: UiStatus.pending.color(context)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'لائحة برنامجك لم تُنشر بعد، لذلك لا تظهر لك الخطة والمواد المتاحة '
                        'ولا يمكنك التسجيل. سيظهر كل شيء بمجرد نشرها من مسئول النظام.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
