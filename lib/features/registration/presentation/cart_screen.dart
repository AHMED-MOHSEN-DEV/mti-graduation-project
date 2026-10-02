import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/course_heading.dart';
import '../../../core/widgets/status_badge.dart';
import '../../courses/presentation/widgets/meetings_list.dart';
import '../data/registration.dart';
import '../providers/registration_providers.dart';
import 'widgets/action_feedback.dart';

/// طلب التسجيل: مواد الطلب + الساعات + الإرسال للمرشد.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _busy = false;

  Future<void> _run(
    Future<String> Function() action,
    String successMessage,
  ) async {
    setState(() => _busy = true);
    await runRegistrationAction(context,
        action: action, successMessage: successMessage);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _remove(Registration registration, CartItem item) async {
    final confirmed = await confirmAction(
      context,
      title: item.isEnrolled ? 'حذف مادة معتمدة' : 'حذف من الطلب',
      message: item.isEnrolled
          ? '${item.title} مادة معتمدة في تسجيلك. حذفها الآن سيُسجَّل كحذف أو '
              'كانسحاب حسب المواعيد الأكاديمية، ولا يمكن التراجع عنه.'
          : registration.isSubmitted
              ? 'سيتم حذف ${item.title}، وسيعود طلبك إلى مسودة '
                  'وتحتاج إلى إرساله للمرشد مرة أخرى.'
              : 'سيتم حذف ${item.title} من الطلب وإتاحة مكانها لطالب آخر.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(registrationActionsProvider).removeCourse(item.enrollmentId),
      'تم حذف ${item.code} من الطلب',
    );
  }

  Future<void> _submit(Registration registration) async {
    final confirmed = await confirmAction(
      context,
      title: 'إرسال الطلب للمرشد',
      message: 'سيتم إرسال ${registration.items.length} مواد '
          '(${registration.totalCredits} ساعة) إلى المرشد الأكاديمي للمراجعة.',
      confirmLabel: 'إرسال',
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(registrationActionsProvider).submitRequest(),
      'تم إرسال الطلب إلى المرشد الأكاديمي',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AsyncValueView<Registration>(
      value: ref.watch(registrationProvider),
      onRetry: () => ref.invalidate(registrationProvider),
      loading: const SkeletonList(count: 4, itemHeight: 110),
      data: _content,
    );
  }

  Widget _content(Registration registration) {
    final request = registration.request;
    final banner = request == null ||
            (request.status == RequestStatus.draft && registration.items.isEmpty)
        ? null
        : _RequestBanner(request);

    if (registration.items.isEmpty) {
      return Column(
        children: [
          if (banner != null)
            Padding(padding: const EdgeInsets.all(16), child: banner),
          Expanded(
            child: EmptyView(
              icon: Icons.assignment_outlined,
              title: 'لم تختر مواد بعد',
              message: 'أضف المواد التي تريد تسجيلها من قائمة المواد المتاحة',
              action: FilledButton.icon(
                onPressed: () => context.go('/student/courses'),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('تصفح المواد'),
              ),
            ),
          ),
        ],
      );
    }

    final summary = _Summary(
      registration: registration,
      busy: _busy,
      onSubmit: () => _submit(registration),
    );
    final items = [
      for (final item in registration.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _CartItemCard(
            item: item,
            onRemove: _busy ? null : () => _remove(registration, item),
          ),
        ),
    ];

    Future<void> refresh() => ref.read(registrationActionsProvider).refresh();

    if (context.isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (banner != null) ...[banner, const SizedBox(height: 12)],
                  ...items,
                ],
              ),
            ),
          ),
          SizedBox(
            width: 360,
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.only(top: 16, end: 16),
              child: summary,
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (banner != null) ...[banner, const SizedBox(height: 12)],
          ...items,
          const SizedBox(height: 6),
          summary,
        ],
      ),
    );
  }
}

/// حالة الطلب، وملاحظة المرشد أو المنسق لو موجودة.
class _RequestBanner extends StatelessWidget {
  const _RequestBanner(this.request);

  final RegistrationRequest request;

  static String _description(RequestStatus status) => switch (status) {
        RequestStatus.draft =>
          'طلبك لم يُرسل بعد. راجع المواد ثم أرسله للمرشد الأكاديمي.',
        RequestStatus.pendingAdvisor =>
          'تم إرسال طلبك، وهو الآن عند المرشد الأكاديمي للمراجعة.',
        RequestStatus.pendingCoordinator =>
          'وافق المرشد الأكاديمي على طلبك، وهو في انتظار اعتماد منسق البرنامج.',
        RequestStatus.approved => 'تم اعتماد تسجيلك لهذا الفصل.',
        RequestStatus.rejected =>
          'تم رفض طلبك. يمكنك تعديل المواد وإرسال طلب جديد.',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = request.status.uiStatus;
    final color = status.color(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: status.background(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(status.icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.status.label,
                  style: theme.textTheme.titleSmall?.copyWith(color: color),
                ),
                const SizedBox(height: 2),
                Text(_description(request.status)),
                if (request.advisorNote != null)
                  _Note('ملاحظة المرشد', request.advisorNote!),
                if (request.coordinatorNote != null)
                  _Note('ملاحظة المنسق', request.coordinatorNote!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.label, this.text);

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: text),
        ]),
        style: theme.textTheme.bodyMedium,
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final meta =
        theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CourseHeading(code: item.code, title: item.title),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(item.uiStatus),
                        if (item.isImprovement) const TagBadge('تحسين'),
                        Text(creditsLabel(item.credits), style: meta),
                        Text('مجموعة ${item.sectionNo}', style: meta),
                      ],
                    ),
                    const SizedBox(height: 6),
                    MeetingsList(item.meetings),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'حذف المادة',
              color: scheme.error,
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

/// إجمالي الساعات من الحد الأقصى + زرار الإرسال.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.registration,
    required this.busy,
    required this.onSubmit,
  });

  final Registration registration;
  final bool busy;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = registration.totalCredits;
    final max = registration.maxCredits;
    final over = max != null && total > max;
    final muted =
        theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('إجمالي الساعات',
                      style: theme.textTheme.titleSmall),
                ),
                Text(
                  max == null ? '$total' : '$total من $max',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (max != null && max > 0) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (total / max).clamp(0, 1),
                  minHeight: 8,
                  color: over ? UiStatus.warning.color(context) : null,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text('عدد المواد: ${registration.items.length}', style: muted),
            if (registration.request?.graduationExtraAllowed ?? false) ...[
              const SizedBox(height: 4),
              Text('مسموح لك بمادة إضافية للتخرج بموافقة المرشد', style: muted),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              style: AppTheme.primaryAction(context),
              onPressed: busy || !registration.canSubmit ? null : onSubmit,
              icon: busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Icon(Icons.send),
              label: const Text('إرسال للمرشد'),
            ),
            if (!registration.canSubmit) ...[
              const SizedBox(height: 6),
              Text(
                registration.request?.status == RequestStatus.approved
                    ? 'تسجيلك معتمد'
                    : 'تم إرسال الطلب بالفعل',
                textAlign: TextAlign.center,
                style: muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
