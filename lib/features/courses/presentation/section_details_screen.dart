import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/async_views.dart';
import '../data/offered_section.dart';
import '../providers/courses_providers.dart';
import 'widgets/section_details_view.dart';
import '../../../core/l10n/l10n.dart';

/// تفاصيل المادة كصفحة كاملة (الموبايل والتابلت).
class SectionDetailsScreen extends ConsumerWidget {
  const SectionDetailsScreen({super.key, required this.sectionId});

  final int? sectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.courseDetails)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.mobileMax),
            child: AsyncValueView<List<OfferedSection>>(
              value: ref.watch(offeredSectionsProvider),
              onRetry: () => ref.invalidate(offeredSectionsProvider),
              loading: const SkeletonList(count: 4),
              data: (sections) {
                final section = sections
                    .where((s) => s.sectionId == sectionId)
                    .firstOrNull;
                if (section == null) {
                  return EmptyView(
                    icon: Icons.search_off,
                    title: context.l10n.thisCourseIsntAvailable,
                  );
                }
                return SectionDetailsView(section: section);
              },
            ),
          ),
        ),
      ),
    );
  }
}
