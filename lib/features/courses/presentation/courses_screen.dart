import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/list_detail_layout.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../registration/providers/registration_providers.dart';
import '../data/offered_section.dart';
import '../providers/courses_providers.dart';
import 'widgets/section_card.dart';
import 'widgets/section_details_view.dart';

/// المواد المتاحة: بحث + فلاتر + قائمة مجمعة حسب المرحلة.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<OfferedSection>>(
      value: ref.watch(offeredSectionsProvider),
      onRetry: () => ref.invalidate(offeredSectionsProvider),
      loading: const SkeletonList(itemHeight: 120),
      data: (sections) {
        if (sections.isEmpty) {
          return const EmptyView(
            icon: Icons.menu_book_outlined,
            title: 'لا توجد مواد مطروحة',
            message: 'لم تُطرح مواد من خطتك الدراسية في الفصل الحالي بعد',
          );
        }
        return ListDetailLayout(
          list: _SectionsPane(sections),
          detail: _DetailPane(sections),
        );
      },
    );
  }
}

class _SectionsPane extends ConsumerWidget {
  const _SectionsPane(this.sections);

  final List<OfferedSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(courseSearchProvider);
    final filter = ref.watch(courseFilterProvider);
    final groups = groupSections(sections, query: query, filter: filter);
    final sideBySide = ListDetailLayout.showsDetail(context);
    final selectedId = sideBySide ? ref.watch(selectedSectionIdProvider) : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: const _SearchField(),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final f in CourseFilter.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(
                    label: Text(
                        '${f.label} (${sections.where(f.accepts).length})'),
                    selected: f == filter,
                    onSelected: (_) =>
                        ref.read(courseFilterProvider.notifier).set(f),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(registrationActionsProvider).refresh(),
            child: groups.isEmpty
                ? LayoutBuilder(
                    // قابل للسحب عشان الـ refresh يشتغل حتى والقائمة فاضية
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: const EmptyView(
                          icon: Icons.search_off,
                          title: 'لا توجد نتائج',
                          message: 'جرّب كلمة بحث أخرى أو غيّر الفلتر',
                        ),
                      ),
                    ),
                  )
                : ListView(
                    key: const Key('sections-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final group in groups) ...[
                        _GroupHeader(group),
                        for (final s in group.sections)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SectionCard(
                              section: s,
                              selected: s.sectionId == selectedId,
                              onTap: () => sideBySide
                                  ? ref
                                      .read(selectedSectionIdProvider.notifier)
                                      .set(s.sectionId)
                                  : context
                                      .push('/student/courses/${s.sectionId}'),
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

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.group);

  final SectionGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          Text(phaseLabel(group.phase), style: theme.textTheme.titleSmall),
          const SizedBox(width: 8),
          Text(
            '${group.sections.length}',
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final _controller =
      TextEditingController(text: ref.read(courseSearchProvider));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _set(String value) =>
      ref.read(courseSearchProvider.notifier).set(value);

  @override
  Widget build(BuildContext context) {
    final hasText = ref.watch(courseSearchProvider).isNotEmpty;

    return TextField(
      controller: _controller,
      onChanged: _set,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'ابحث بكود المادة أو اسمها',
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        suffixIcon: hasText
            ? IconButton(
                tooltip: 'مسح',
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  _set('');
                },
              )
            : null,
      ),
    );
  }
}

class _DetailPane extends ConsumerWidget {
  const _DetailPane(this.sections);

  final List<OfferedSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedSectionIdProvider);
    final section =
        sections.where((s) => s.sectionId == selectedId).firstOrNull;

    if (section == null) {
      return const EmptyView(
        icon: Icons.touch_app_outlined,
        title: 'اختر مادة لعرض تفاصيلها',
      );
    }
    return SectionDetailsView(
        key: ValueKey(section.sectionId), section: section);
  }
}
