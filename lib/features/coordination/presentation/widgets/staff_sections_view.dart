import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../courses/presentation/widgets/meetings_list.dart';
import '../../data/coordination_models.dart';
import '../../providers/coordination_providers.dart';

/// شعب فصل بسعتها وعدد المسجلين وقوائم الانتظار، مع بحث وفلاتر.
/// المنسق بيقراها بس، والأدمن بيستخدمها مع [onTap] و [header] لتعديل الشعب.
class StaffSectionsView extends ConsumerWidget {
  const StaffSectionsView({
    super.key,
    this.semesterId,
    this.header,
    this.onTap,
  });

  /// null = الفصل الحالي.
  final int? semesterId;

  /// بيتحط فوق البحث (مثلًا اختيار الفصل وزرار إضافة شعبة).
  final Widget? header;
  final void Function(StaffSection section)? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = staffSectionsProvider(semesterId);

    return AsyncValueView<List<StaffSection>>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      loading: const SkeletonList(itemHeight: 110),
      data: (sections) {
        final query = ref.watch(sectionSearchProvider);
        final filter = ref.watch(sectionFilterProvider);
        final shown = [
          for (final s in sections)
            if (filter.accepts(s) && s.matches(query)) s,
        ];

        return Column(
          children: [
            ?header,
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: ref.read(sectionSearchProvider.notifier).set,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'ابحث بكود المادة أو اسمها أو المدرس',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final f in SectionFilter.values)
                      FilterChip(
                        label: Text('${f.label} (${sections.where(f.accepts).length})'),
                        selected: f == filter,
                        onSelected: (_) =>
                            ref.read(sectionFilterProvider.notifier).set(f),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(provider.future),
                child: shown.isEmpty
                    ? LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: constraints.maxHeight,
                            child: EmptyView(
                              icon: sections.isEmpty
                                  ? Icons.view_list_outlined
                                  : Icons.search_off,
                              title: sections.isEmpty
                                  ? 'لا توجد شعب مطروحة'
                                  : 'لا توجد نتائج',
                              message: sections.isEmpty
                                  ? 'لم تُطرح شعب في هذا الفصل بعد'
                                  : 'جرّب كلمة بحث أخرى أو غيّر الفلتر',
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        key: const Key('sections-list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: shown.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => SectionCard(
                          shown[i],
                          onTap: onTap == null ? null : () => onTap!(shown[i]),
                        ),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard(this.section, {super.key, this.onTap});

  final StaffSection section;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final s = section;

    return Card(
      margin: EdgeInsets.zero,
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
                  Expanded(child: CourseHeading(code: s.code, title: s.title)),
                  Text('شعبة ${s.sectionNo}', style: muted),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: s.fill,
                        minHeight: 8,
                        color: s.isFull
                            ? UiStatus.warning.color(context)
                            : s.isNearlyFull
                                ? UiStatus.pending.color(context)
                                : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${s.enrolledCount} من ${s.capacity}',
                      key: Key('capacity-${s.sectionId}'),
                      style: theme.textTheme.titleSmall),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (s.isFull)
                    const StatusBadge(UiStatus.warning, label: 'ممتلئة')
                  else if (s.isNearlyFull)
                    const StatusBadge(UiStatus.pending, label: 'قريبة من الامتلاء'),
                  if (s.waitlistCount > 0)
                    StatusBadge(UiStatus.warning,
                        label: 'انتظار: ${s.waitlistCount}', showIcon: false),
                  if (s.instructorId == null)
                    const StatusBadge(UiStatus.locked, label: 'بدون مدرس', showIcon: false)
                  else
                    Text(s.instructorName ?? '', style: muted),
                  Text(creditsLabel(s.credits), style: muted),
                  Text('معتمد: ${s.confirmedCount}', style: muted),
                ],
              ),
              if (s.meetings.isNotEmpty) ...[
                const SizedBox(height: 6),
                MeetingsList(s.meetings),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
