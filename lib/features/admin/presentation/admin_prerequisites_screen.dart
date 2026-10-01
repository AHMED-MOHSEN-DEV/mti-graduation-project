import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/list_detail_layout.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/course_heading.dart';
import '../../auth/data/user_role.dart';
import '../../auth/providers/auth_providers.dart';
import '../../manager/presentation/widgets/course_form_dialog.dart';
import '../data/prerequisite_models.dart';
import '../providers/admin_providers.dart';
import 'widgets/course_prerequisites_view.dart';

/// إدارة المتطلبات السابقة: قائمة المواد + متطلبات المادة المختارة.
class AdminPrerequisitesScreen extends ConsumerWidget {
  const AdminPrerequisitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<CoursePrerequisites>>(
      value: ref.watch(prerequisiteMapProvider),
      onRetry: () => ref.invalidate(prerequisiteMapProvider),
      loading: const SkeletonList(itemHeight: 64),
      data: (courses) {
        if (courses.isEmpty) {
          return const EmptyView(
            icon: Icons.account_tree_outlined,
            title: 'لا توجد مواد',
            message: 'لم تُضف مواد إلى النظام بعد',
          );
        }
        return ListDetailLayout(
          list: _CoursesPane(courses),
          detail: _DetailPane(courses),
        );
      },
    );
  }
}

/// صفحة متطلبات مادة واحدة (للموبايل والتابلت).
class CoursePrerequisitesScreen extends ConsumerWidget {
  const CoursePrerequisitesScreen({super.key, required this.courseId});

  final int? courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('متطلبات المادة')),
      body: SafeArea(
        child: AsyncValueView<List<CoursePrerequisites>>(
          value: ref.watch(prerequisiteMapProvider),
          onRetry: () => ref.invalidate(prerequisiteMapProvider),
          loading: const SkeletonList(itemHeight: 64),
          data: (courses) {
            final course =
                courses.where((c) => c.courseId == courseId).firstOrNull;
            if (course == null) {
              return const EmptyView(
                  icon: Icons.search_off, title: 'هذه المادة غير موجودة');
            }
            return CoursePrerequisitesView(course: course);
          },
        ),
      ),
    );
  }
}

class _CoursesPane extends ConsumerWidget {
  const _CoursesPane(this.courses);

  final List<CoursePrerequisites> courses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final groups =
        groupCourses(courses, query: ref.watch(adminCourseSearchProvider));
    final sideBySide = ListDetailLayout.showsDetail(context);
    final selectedId =
        sideBySide ? ref.watch(selectedAdminCourseIdProvider) : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: ref.read(adminCourseSearchProvider.notifier).set,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'ابحث بكود المادة أو اسمها',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              // مسئول النظام بس هو اللي يضيف مواد للكتالوج
              if (ref.watch(userRoleProvider).value == UserRole.systemManager) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'مادة جديدة',
                  icon: const Icon(Icons.add),
                  onPressed: () => showCourseFormDialog(
                    context,
                    onSaved: (id) => ref
                        .read(selectedAdminCourseIdProvider.notifier)
                        .set(id),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(prerequisiteActionsProvider).refresh(),
            child: groups.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: const EmptyView(
                          icon: Icons.search_off,
                          title: 'لا توجد نتائج',
                          message: 'جرّب كلمة بحث أخرى',
                        ),
                      ),
                    ),
                  )
                : ListView(
                    key: const Key('admin-courses-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      for (final group in groups) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Row(
                            children: [
                              Text(group.label,
                                  style: theme.textTheme.titleSmall),
                              const SizedBox(width: 8),
                              Text(
                                '${group.courses.length}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(child: Divider()),
                            ],
                          ),
                        ),
                        for (final c in group.courses)
                          ListTile(
                            selected: c.courseId == selectedId,
                            selectedTileColor:
                                theme.colorScheme.secondaryContainer,
                            title: CourseHeading(code: c.code, title: c.title),
                            trailing: Text(
                              c.prerequisites.isEmpty
                                  ? 'بدون متطلبات'
                                  : 'المتطلبات: ${c.prerequisites.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant),
                            ),
                            onTap: () => sideBySide
                                ? ref
                                    .read(
                                        selectedAdminCourseIdProvider.notifier)
                                    .set(c.courseId)
                                : context.push('/admin/course/${c.courseId}'),
                          ),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _DetailPane extends ConsumerWidget {
  const _DetailPane(this.courses);

  final List<CoursePrerequisites> courses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedAdminCourseIdProvider);
    final course = courses.where((c) => c.courseId == selectedId).firstOrNull;

    if (course == null) {
      return const EmptyView(
        icon: Icons.touch_app_outlined,
        title: 'اختر مادة لإدارة متطلباتها',
      );
    }
    return CoursePrerequisitesView(
        key: ValueKey(course.courseId), course: course);
  }
}
