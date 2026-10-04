import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../data/grade_models.dart';
import '../providers/admin_providers.dart';
import '../../../core/l10n/l10n.dart';

/// قائمة الطلاب. الضغط على طالب بيفتح جدول درجاته.
class AdminStudentsScreen extends ConsumerStatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  ConsumerState<AdminStudentsScreen> createState() =>
      _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends ConsumerState<AdminStudentsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return AsyncValueView<List<AdminStudent>>(
      value: ref.watch(adminStudentsProvider),
      onRetry: () => ref.invalidate(adminStudentsProvider),
      loading: const SkeletonList(itemHeight: 64),
      data: (students) {
        if (students.isEmpty) {
          return EmptyView(
            icon: Icons.school_outlined,
            title: context.l10n.noStudents,
            message: context.l10n.noStudentAccountsHaveBeen,
          );
        }
        final shown = [
          for (final s in students)
            if (s.matches(_query)) s,
        ];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: context.l10n.searchByUniversityCodeOr,
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(adminStudentsProvider.future),
                child: shown.isEmpty
                    ? ListView(
                        children: [
                          SizedBox(height: 80),
                          EmptyView(
                              icon: Icons.search_off, title: context.l10n.noResults),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final s = shown[i];
                          return ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.universityCode,
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    fontFamily: AppTheme.monoFontFamily,
                                    fontSize: 12,
                                    color: muted,
                                  ),
                                ),
                                Text(s.fullName),
                              ],
                            ),
                            subtitle: Text(
                              [
                                s.program,
                                levelLabel(s.level),
                                context.l10n.ofCredits(s.earnedCredits, s.totalCredits),
                              ].join(' · '),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(context.l10n.gpa,
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(color: muted)),
                                Text(s.gpa?.toStringAsFixed(2) ?? '—',
                                    style: theme.textTheme.titleMedium),
                              ],
                            ),
                            onTap: () =>
                                context.push('/admin/students/${s.id}'),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}
