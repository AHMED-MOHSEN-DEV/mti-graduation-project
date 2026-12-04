import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/list_detail_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../registration/data/review_request.dart';
import '../providers/coordination_providers.dart';
import 'widgets/approval_detail_view.dart';
import 'widgets/export_registrations_button.dart';
import '../../../core/l10n/l10n.dart';

/// طلبات الاعتماد النهائي: اللي مستنية قرارك أول، والتفاصيل جنب القائمة على الديسكتوب.
/// [basePath] هو مسار الدور (`/coordinator` أو `/admin`) لفتح الطلب كصفحة على الموبايل.
class ApprovalsScreen extends ConsumerWidget {
  const ApprovalsScreen({super.key, required this.basePath});

  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<ReviewRequest>>(
      value: ref.watch(coordinatorRequestsProvider),
      onRetry: () => ref.invalidate(coordinatorRequestsProvider),
      loading: const SkeletonList(itemHeight: 84),
      data: (requests) => ListDetailLayout(
        selection: ref.watch(selectedApprovalIdProvider),
        onClose: () => ref.read(selectedApprovalIdProvider.notifier).set(null),
        listWidth: 400,
        list: _Pane(requests, basePath: basePath),
        detail: _DetailPane(requests, basePath: basePath),
      ),
    );
  }
}

class _Pane extends ConsumerWidget {
  const _Pane(this.requests, {required this.basePath});

  final List<ReviewRequest> requests;
  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(approvalSearchProvider);
    final filter = ref.watch(approvalFilterProvider);
    final shown = [
      for (final r in requests)
        if (filter.accepts(r) && r.matches(query)) r,
    ];
    final sideBySide = ListDetailLayout.showsDetail(context);
    final selectedId = sideBySide ? ref.watch(selectedApprovalIdProvider) : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: ref.read(approvalSearchProvider.notifier).set,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: context.l10n.searchByUniversityCodeOr,
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // التسجيل المعتمد كملف لسيرفر الجامعة
              const ExportRegistrationsButton(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 8,
              children: [
                for (final f in ApprovalFilter.values)
                  FilterChip(
                    label: Text('${f.label} (${requests.where(f.accepts).length})'),
                    selected: f == filter,
                    onSelected: (_) =>
                        ref.read(approvalFilterProvider.notifier).set(f),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(coordinationActionsProvider).refresh(),
            child: shown.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: _empty(requests.isEmpty, filter),
                      ),
                    ),
                  )
                : ListView.separated(
                    key: const Key('approvals-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _Card(
                      shown[i],
                      selected: shown[i].requestId == selectedId,
                      onTap: () => sideBySide
                          ? ref
                              .read(selectedApprovalIdProvider.notifier)
                              .set(shown[i].requestId)
                          : context.push('$basePath/request/${shown[i].requestId}'),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _empty(bool noRequestsAtAll, ApprovalFilter filter) {
    if (noRequestsAtAll) {
      return EmptyView(
        icon: Icons.inbox_outlined,
        title: tr.noRequests,
        message: tr.noApprovalRequestHasReached,
      );
    }
    return EmptyView(
      icon: filter == ApprovalFilter.pending ? Icons.task_alt : Icons.search_off,
      title: filter == ApprovalFilter.pending
          ? tr.noRequestsAreWaitingFor2
          : tr.noResults,
      message: filter == ApprovalFilter.pending
          ? tr.youHaveMadeADecision
          : tr.tryADifferentSearchOr,
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.request, {required this.selected, required this.onTap});

  final ReviewRequest request;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final submitted = request.submittedAt;

    return Card(
      margin: EdgeInsets.zero,
      color: selected ? scheme.secondaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.universityCode,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontFamily: AppTheme.monoFontFamily,
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(request.fullName, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(request.status.uiStatus,
                      label: coordinatorStatusLabel(request.status)),
                  Text(
                    request.maxCredits == null
                        ? creditsLabel(request.totalCredits)
                        : context.l10n.ofCredits2(request.totalCredits, request.maxCredits ?? 0),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  if (request.overLimit)
                    StatusBadge(UiStatus.warning, label: context.l10n.overTheLimit, showIcon: false),
                  if (submitted != null)
                    Text(formatDate(submitted),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPane extends ConsumerWidget {
  const _DetailPane(this.requests, {required this.basePath});

  final List<ReviewRequest> requests;
  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(selectedApprovalIdProvider);
    final request = requests.where((r) => r.requestId == id).firstOrNull;
    if (request == null) {
      return EmptyView(
        icon: Icons.touch_app_outlined,
        title: context.l10n.selectARequestToReview,
      );
    }
    return ApprovalDetailView(
        key: ValueKey(request.requestId), request: request, basePath: basePath);
  }
}

/// طلب واحد كصفحة كاملة (للموبايل والتابلت).
class ApprovalDetailScreen extends ConsumerWidget {
  const ApprovalDetailScreen({super.key, required this.requestId, required this.basePath});

  final int? requestId;
  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reviewRequest)),
      body: SafeArea(
        child: AsyncValueView<List<ReviewRequest>>(
          value: ref.watch(coordinatorRequestsProvider),
          onRetry: () => ref.invalidate(coordinatorRequestsProvider),
          loading: const SkeletonList(itemHeight: 84),
          data: (requests) {
            final request =
                requests.where((r) => r.requestId == requestId).firstOrNull;
            if (request == null) {
              return EmptyView(
                  icon: Icons.search_off, title: context.l10n.thisRequestDoesntExist);
            }
            return ApprovalDetailView(request: request, basePath: basePath);
          },
        ),
      ),
    );
  }
}
