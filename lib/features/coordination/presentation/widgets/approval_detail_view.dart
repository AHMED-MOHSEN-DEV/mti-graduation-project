import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../registration/data/registration.dart';
import '../../../registration/data/review_request.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../../registration/presentation/widgets/review_request_parts.dart';
import '../../providers/coordination_providers.dart';

/// طلب تسجيل موافق عليه من المرشد: بيانات الطالب ومواده والساعات، وقرار الاعتماد النهائي.
/// [basePath] هو مسار الدور (`/coordinator` أو `/admin`) لفتح خطة الطالب.
class ApprovalDetailView extends ConsumerStatefulWidget {
  const ApprovalDetailView({super.key, required this.request, required this.basePath});

  final ReviewRequest request;
  final String basePath;

  @override
  ConsumerState<ApprovalDetailView> createState() => _ApprovalDetailViewState();
}

class _ApprovalDetailViewState extends ConsumerState<ApprovalDetailView> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _noteError;

  ReviewRequest get _request => widget.request;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<String> Function() action, String successMessage) async {
    setState(() => _busy = true);
    final ok = await runRegistrationAction(context,
        action: action, successMessage: successMessage);
    if (ok) _note.clear();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _approve() async {
    final confirmed = await confirmAction(
      context,
      title: 'اعتماد التسجيل',
      message: 'سيتم اعتماد تسجيل ${_request.fullName} '
          '(${_request.items.length} مواد، ${_request.totalCredits} ساعة) نهائيًا '
          'وتسجيل المواد في جدوله.',
      confirmLabel: 'اعتماد',
    );
    if (!confirmed) return;
    final note = _note.text.trim();
    await _run(
      () => ref
          .read(coordinationActionsProvider)
          .approve(_request.requestId, note: note.isEmpty ? null : note),
      'تم اعتماد تسجيل ${_request.fullName}',
    );
  }

  Future<void> _reject() async {
    final note = _note.text.trim();
    if (note.isEmpty) {
      setState(() => _noteError = 'اكتب سبب الرفض ليصل للطالب');
      return;
    }
    setState(() => _noteError = null);
    final confirmed = await confirmAction(
      context,
      title: 'رفض الطلب',
      message: 'سيتم رفض طلب ${_request.fullName} وإرجاع الأماكن المحجوزة، '
          'وسيصل السبب للطالب ليعدّل طلبه.',
      confirmLabel: 'رفض',
      destructive: true,
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(coordinationActionsProvider).reject(_request.requestId, note: note),
      'تم رفض الطلب وإرجاع الأماكن',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final request = _request;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        RequestStudentHeader(request),
        const SizedBox(height: 12),
        RequestStatusBanner(request, statusLabel: coordinatorStatusLabel),
        const SizedBox(height: 16),
        _AdvisorNote(request),
        RequestCreditsCard(request),
        const SizedBox(height: 16),
        Text('المواد المطلوبة', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (request.items.isEmpty)
          Text('لا توجد مواد في هذا الطلب',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant))
        else
          for (final item in request.items) RequestItemCard(item),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('open-student'),
            onPressed: () =>
                context.push('${widget.basePath}/student/${request.studentId}'),
            icon: const Icon(Icons.account_tree_outlined),
            label: const Text('عرض الخطة الدراسية للطالب'),
          ),
        ),
        const SizedBox(height: 8),
        if (request.status == RequestStatus.pendingCoordinator)
          _decision(context)
        else
          _decided(context),
      ],
    );
  }

  Widget _decision(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('قرار الاعتماد', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            TextField(
              key: const Key('coordinator-note'),
              controller: _note,
              minLines: 2,
              maxLines: 4,
              onChanged: (_) {
                if (_noteError != null) setState(() => _noteError = null);
              },
              decoration: InputDecoration(
                labelText: 'ملاحظة للطالب',
                helperText: 'اختيارية عند الاعتماد، ومطلوبة عند الرفض',
                errorText: _noteError,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('approve'),
                    style: AppTheme.primaryAction(context),
                    onPressed: _busy ? null : _approve,
                    icon: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : const Icon(Icons.verified_outlined),
                    label: const Text('اعتماد'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('reject'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      foregroundColor: theme.colorScheme.error,
                    ),
                    onPressed: _busy ? null : _reject,
                    icon: const Icon(Icons.close),
                    label: const Text('رفض'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _decided(BuildContext context) {
    final request = _request;
    if (request.coordinatorNote == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text.rich(
          TextSpan(children: [
            const TextSpan(
                text: 'ملاحظتك: ',
                style: TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: request.coordinatorNote),
          ]),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

/// مين المرشد اللي وافق، وملاحظته لو كتب.
class _AdvisorNote extends StatelessWidget {
  const _AdvisorNote(this.request);

  final ReviewRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (request.advisorName == null && request.advisorNote == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (request.advisorName != null)
                Text('المرشد الأكاديمي: ${request.advisorName}',
                    key: const Key('advisor-name'),
                    style: theme.textTheme.titleSmall),
              if (request.advisorNote != null) ...[
                const SizedBox(height: 4),
                Text('ملاحظته: ${request.advisorNote}', style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
