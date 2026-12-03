import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/layout/list_detail_layout.dart';
import '../../../core/layout/slide_over_panel.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/course_heading.dart';
import '../../../core/widgets/prerequisite_tree.dart';
import '../../auth/providers/auth_providers.dart';
import '../../manager/data/manager_models.dart';
import '../../manager/presentation/widgets/course_form_dialog.dart';
import '../../manager/providers/catalog_providers.dart';
import '../data/prerequisite_models.dart';
import '../providers/admin_providers.dart';
import 'widgets/course_prerequisites_view.dart';
import '../../../core/l10n/l10n.dart';

/// إدارة المتطلبات السابقة: قائمة المواد + متطلبات المادة المختارة.
class AdminPrerequisitesScreen extends ConsumerWidget {
  const AdminPrerequisitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(adminCoursesTreeViewProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SegmentedButton<bool>(
              key: const Key('courses-view-mode'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.view_list_outlined),
                  label: Text(context.l10n.viewList),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.account_tree_outlined),
                  label: Text(context.l10n.viewTree),
                ),
              ],
              selected: {tree},
              onSelectionChanged: (s) =>
                  ref.read(adminCoursesTreeViewProvider.notifier).set(s.first),
            ),
          ),
        ),
        Expanded(
          child: tree
              ? const _ProgramTree()
              : AsyncValueView<List<CoursePrerequisites>>(
                  value: ref.watch(adminCoursesMapProvider),
                  onRetry: () => ref.invalidate(prerequisiteMapProvider),
                  loading: const SkeletonList(itemHeight: 64),
                  data: (courses) {
                    // برنامج خطته فاضية: القائمة بتفضل ظاهرة باختيار البرنامج
                    if (courses.isEmpty &&
                        ref.watch(listProgramIdProvider) == null) {
                      return EmptyView(
                        icon: Icons.account_tree_outlined,
                        title: context.l10n.noCourses,
                        message: context.l10n.noCoursesHaveBeenAdded,
                      );
                    }
                    return ListDetailLayout(
                      selection: ref.watch(selectedAdminCourseIdProvider),
                      onClose: () => ref
                          .read(selectedAdminCourseIdProvider.notifier)
                          .set(null),
                      list: _CoursesPane(courses),
                      detail: _DetailPane(courses),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// شجرة مواد برنامج واحد: الضغط على مادة بيعلّم سلسلتها، و"إدارة المتطلبات"
/// بيفتح المتطلبات جنب الشجرة على الديسكتوب، أو كصفحة على الموبايل والتابلت.
class _ProgramTree extends ConsumerWidget {
  const _ProgramTree();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programs = ref.watch(programsProvider);
    return AsyncValueView<List<ProgramOption>>(
      value: programs,
      onRetry: () => ref.invalidate(programsProvider),
      loading: const SkeletonList(itemHeight: 96),
      data: (all) {
        if (all.isEmpty) {
          return EmptyView(
            icon: Icons.school_outlined,
            title: context.l10n.noCourses,
            message: context.l10n.noCoursesHaveBeenAdded,
          );
        }
        final picked = ref.watch(treeProgramIdProvider);
        final program =
            all.where((p) => p.id == picked).firstOrNull ?? all.first;
        final selectedId = ref.watch(selectedAdminCourseIdProvider);
        final sideBySide = context.isDesktop;

        final picker = DropdownMenu<int>(
          key: const Key('tree-program'),
          initialSelection: program.id,
          label: Text(context.l10n.program),
          width: context.isMobile ? 150 : 280,
          dropdownMenuEntries: [
            for (final p in all)
              DropdownMenuEntry(
                value: p.id,
                label: '${p.code} · ${p.displayName}',
              ),
          ],
          onSelected: (id) => ref.read(treeProgramIdProvider.notifier).set(id),
        );

        return AsyncValueView<List<CoursePrerequisites>>(
          value: ref.watch(programPrerequisiteMapProvider(program.id)),
          onRetry: () =>
              ref.invalidate(programPrerequisiteMapProvider(program.id)),
          loading: const SkeletonList(itemHeight: 96),
          data: (courses) {
            final selected = courses
                .where((c) => c.courseId == selectedId)
                .firstOrNull;
            final tree = PrerequisiteTree(
              key: ValueKey(program.id),
              toolbarLeading: picker,
              onlyLinkedByDefault: true,
              openLabel: context.l10n.treeManage,
              onOpen: (c) => sideBySide
                  ? ref.read(selectedAdminCourseIdProvider.notifier).set(c.id)
                  : context.push(coursePrerequisitesPath(c.id, program.id)),
              courses: [
                for (final c in courses)
                  TreeCourse(
                    id: c.courseId,
                    code: c.code,
                    title: c.title,
                    credits: c.credits,
                    year: c.planYear,
                    term: c.planTerm,
                    elective: c.requirement == 'elective',
                    statusLabel: c.prerequisites.isEmpty
                        ? context.l10n.noPrerequisites
                        : context.l10n.prerequisites(c.prerequisites.length),
                    prerequisites: [for (final p in c.prerequisites) p.code],
                  ),
              ],
            );
            if (!sideBySide) return tree;
            void close() =>
                ref.read(selectedAdminCourseIdProvider.notifier).set(null);
            // المتطلبات بتطلع فوق الشجرة من الجنب، والشجرة فاضلة بعرضها كامل تحتها
            return SlideOverPanel(
              open: selected != null,
              width: 440,
              onDismiss: close,
              panel: selected == null
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: IconButton(
                            tooltip: context.l10n.close,
                            icon: const Icon(Icons.close),
                            onPressed: close,
                          ),
                        ),
                        Expanded(
                          child: CoursePrerequisitesView(
                            key: ValueKey(selected.courseId),
                            course: selected,
                          ),
                        ),
                      ],
                    ),
              child: tree,
            );
          },
        );
      },
    );
  }
}

/// مسار صفحة متطلبات مادة، ومعاه البرنامج لأن المتطلبات بتختلف من برنامج للتاني.
String coursePrerequisitesPath(int? courseId, int? programId) =>
    '/admin/course/$courseId${programId == null ? '' : '?program=$programId'}';

/// صفحة متطلبات مادة واحدة (للموبايل والتابلت).
class CoursePrerequisitesScreen extends ConsumerWidget {
  const CoursePrerequisitesScreen({
    super.key,
    required this.courseId,
    this.programId,
  });

  final int? courseId;

  /// البرنامج اللي هتتعدل متطلباته. null = أول برنامج المادة فيه.
  final int? programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.coursePrerequisites)),
      body: SafeArea(
        child: AsyncValueView<List<CoursePrerequisites>>(
          value: programId == null
              ? ref.watch(prerequisiteMapProvider)
              : ref.watch(programPrerequisiteMapProvider(programId!)),
          onRetry: () => ref.invalidate(prerequisiteMapProvider),
          loading: const SkeletonList(itemHeight: 64),
          data: (courses) {
            final course = courses
                .where((c) => c.courseId == courseId)
                .firstOrNull;
            if (course == null) {
              return EmptyView(
                icon: Icons.search_off,
                title: context.l10n.thisCourseDoesntExist,
              );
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
    final groups = groupCourses(
      courses,
      query: ref.watch(adminCourseSearchProvider),
    );
    final sideBySide = ListDetailLayout.showsDetail(context);
    final selectedId = sideBySide
        ? ref.watch(selectedAdminCourseIdProvider)
        : null;

    final programs = ref.watch(programsProvider).value ?? const [];
    final programId = ref.watch(listProgramIdProvider);

    return Column(
      children: [
        // المتطلبات تبع البرنامج: نفس المادة ممكن متطلباتها تختلف بين برامج اللائحة
        if (programs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DropdownMenu<int?>(
                key: const Key('list-program'),
                initialSelection: programId,
                label: Text(context.l10n.program),
                width: context.isMobile ? 240 : 320,
                dropdownMenuEntries: [
                  DropdownMenuEntry(
                    value: null,
                    label: context.l10n.allPrograms,
                  ),
                  for (final p in programs)
                    DropdownMenuEntry(
                      value: p.id,
                      label: '${p.code} · ${p.displayName}',
                    ),
                ],
                onSelected: (id) {
                  ref.read(selectedAdminCourseIdProvider.notifier).set(null);
                  ref.read(listProgramIdProvider.notifier).set(id);
                },
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('admin-course-search'),
                  onChanged: ref.read(adminCourseSearchProvider.notifier).set,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: context.l10n.searchByCourseCodeOr,
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              // الأدمن ومسئول النظام بيضيفوا مواد للكتالوج
              if (ref.watch(userRoleProvider).value?.canEditCatalog ??
                  false) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: context.l10n.newCourse,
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
                        child: EmptyView(
                          icon: Icons.search_off,
                          title: context.l10n.noResults,
                          message: context.l10n.tryADifferentSearch,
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
                              Text(
                                group.label,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${group.courses.length}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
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
                                  ? context.l10n.noPrerequisites
                                  : context.l10n.prerequisites(
                                      c.prerequisites.length,
                                    ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            onTap: () => sideBySide
                                ? ref
                                      .read(
                                        selectedAdminCourseIdProvider.notifier,
                                      )
                                      .set(c.courseId)
                                : context.push(
                                    coursePrerequisitesPath(
                                      c.courseId,
                                      c.programId,
                                    ),
                                  ),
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
      return EmptyView(
        icon: Icons.touch_app_outlined,
        title: context.l10n.selectACourseToManage,
      );
    }
    return CoursePrerequisitesView(
      key: ValueKey(course.courseId),
      course: course,
    );
  }
}
