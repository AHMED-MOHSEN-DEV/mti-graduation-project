import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/list_detail_layout.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/course_heading.dart';
import '../../courses/presentation/widgets/meetings_list.dart';
import '../data/teaching_models.dart';
import '../providers/teaching_providers.dart';
import 'widgets/section_roster_view.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_router.dart';

/// شعب عضو هيئة التدريس في الفصل الحالي. الضغط على شعبة بيفتح كشف طلابها لرصد الدرجات.
class TeachingSectionsScreen extends ConsumerWidget {
  const TeachingSectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<TeachingSection>>(
      value: ref.watch(teachingSectionsProvider),
      onRetry: () => ref.invalidate(teachingSectionsProvider),
      loading: const SkeletonList(itemHeight: 110),
      data: (sections) {
        if (sections.isEmpty) {
          return EmptyView(
            icon: Icons.school_outlined,
            title: context.l10n.noSections,
            message: context.l10n.youHaventBeenAssignedTo,
          );
        }
        return ListDetailLayout(
          selection: ref.watch(selectedTeachingSectionProvider),
          onClose: () => ref.read(selectedTeachingSectionProvider.notifier).set(null),
          listWidth: 400,
          list: _Pane(sections),
          detail: _DetailPane(sections),
        );
      },
    );
  }
}

class _Pane extends ConsumerWidget {
  const _Pane(this.sections);

  final List<TeachingSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(teachingSearchProvider);
    final shown = [
      for (final s in sections)
        if (s.matches(query)) s,
    ];
    final sideBySide = ListDetailLayout.showsDetail(context);
    final selectedId = sideBySide ? ref.watch(selectedTeachingSectionProvider) : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: ref.read(teachingSearchProvider.notifier).set,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: context.l10n.searchByCourseCodeOr,
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(teachingSectionsProvider.future),
            child: shown.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 80),
                      EmptyView(icon: Icons.search_off, title: context.l10n.noResults),
                    ],
                  )
                : ListView.separated(
                    key: const Key('teaching-sections'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _SectionCard(
                      shown[i],
                      selected: shown[i].sectionId == selectedId,
                      onTap: () => sideBySide
                          ? ref
                              .read(selectedTeachingSectionProvider.notifier)
                              .set(shown[i].sectionId)
                          : context.push(AppRoutes.advisorSection(shown[i].sectionId)),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section, {required this.selected, required this.onTap});

  final TeachingSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Card(
      margin: EdgeInsets.zero,
      color: selected ? theme.colorScheme.secondaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: CourseHeading(code: section.code, title: section.title)),
                  Text(context.l10n.section2(section.sectionNo), style: muted),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(creditsLabel(section.credits), style: muted),
                  Text(context.l10n.approvedStudents(section.confirmedCount), style: muted),
                  Text(context.l10n.capacity2(section.capacity), style: muted),
                ],
              ),
              if (section.meetings.isNotEmpty) ...[
                const SizedBox(height: 6),
                MeetingsList(section.meetings),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPane extends ConsumerWidget {
  const _DetailPane(this.sections);

  final List<TeachingSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(selectedTeachingSectionProvider);
    final section = sections.where((s) => s.sectionId == id).firstOrNull;
    if (section == null) {
      return EmptyView(
        icon: Icons.touch_app_outlined,
        title: context.l10n.selectASectionToRecord,
      );
    }
    return SectionRosterView(key: ValueKey(section.sectionId), section: section);
  }
}

/// كشف شعبة واحدة كصفحة كاملة (للموبايل والتابلت).
class SectionRosterScreen extends ConsumerWidget {
  const SectionRosterScreen({super.key, required this.sectionId});

  final int? sectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.studentRoster)),
      body: SafeArea(
        child: AsyncValueView<List<TeachingSection>>(
          value: ref.watch(teachingSectionsProvider),
          onRetry: () => ref.invalidate(teachingSectionsProvider),
          loading: const SkeletonList(itemHeight: 110),
          data: (sections) {
            final section = sections.where((s) => s.sectionId == sectionId).firstOrNull;
            if (section == null) {
              return EmptyView(
                  icon: Icons.search_off, title: context.l10n.thisSectionDoesntExist);
            }
            return SectionRosterView(section: section);
          },
        ),
      ),
    );
  }
}
