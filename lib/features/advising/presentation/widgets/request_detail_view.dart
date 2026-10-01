import '../../../registration/data/review_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/status_style.dart';
import '../../../registration/presentation/widgets/review_request_parts.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../providers/advising_providers.dart';

/// طلب تسجيل لطالب: بياناته ومواده والساعات، وقرار المرشد (موافقة / رفض بملاحظة).
/// بيتعرض جنب القائمة على الديسكتوب، وكصفحة على الموبايل.
class RequestDetailView extends ConsumerStatefulWidget {
  const RequestDetailView({super.key, required this.request});

  final ReviewRequest request;

  @override
  ConsumerState<RequestDetailView> createState() => _RequestDetailViewState();
}

class _RequestDetailViewState extends ConsumerState<RequestDetailView> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _noteError;

  ReviewRequest get _request => widget.request;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<String> Function() action,
    String successMessage,
  ) async {
    setState(() => _busy = true);
    final ok = await runRegistrationAction(context,
        action: action, successMessage: successMessage);
    if (ok) _note.clear();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _approve() async {
    final confirmed = await confirmAction(
      context,
      title: 'الموافقة على الطلب',
      message: 'سيتم تحويل طلب ${_request.fullName} '
          '(${_request.totalCredits} ساعة) إلى منسق البرنامج للاعتماد النهائي.',
      confirmLabel: 'موافقة',
    );
    if (!confirmed) return;
    final note = _note.text.trim();
    await _run(
      () => ref
          .read(advisingActionsProvider)
          .approve(_request.requestId, note: note.isEmpty ? null : note),
      'تمت الموافقة وتحويل الطلب إلى منسق البرنامج',
    );
  }

  Future<void> _reject() async {
    final note = _note.text.trim();
    if (note.isEmpty) {
      // السبب بيوصل للطالب، فمطلوب عشان يعرف يعدّل طلبه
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
      () => ref.read(advisingActionsProvider).reject(_request.requestId, note: note),
      'تم رفض الطلب وإرجاع الأماكن',
    );
  }

  Future<void> _allowExtra() async {
    final confirmed = await confirmAction(
      context,
      title: 'مادة إضافية للتخرج',
      message: 'سيُسمح لـ ${_request.fullName} بمادة إضافية فوق الحد الأقصى للساعات '
          'إذا كانت تؤدي للتخرج. لا يمكن التراجع عن هذا السماح.',
      confirmLabel: 'سماح',
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(advisingActionsProvider).allowGraduationExtra(_request.requestId),
      'تم السماح بمادة إضافية للتخرج',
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
        RequestStatusBanner(request, statusLabel: advisorStatusLabel),
        const SizedBox(height: 16),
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
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('open-student'),
            onPressed: () => context.push('/advisor/student/${request.studentId}'),
            icon: const Icon(Icons.account_tree_outlined),
            label: const Text('عرض الخطة الدراسية للطالب'),
          ),
        ),
        const SizedBox(height: 8),
        if (request.isPending) _decision(context) else _decided(context),
      ],
    );
  }

  Widget _decision(BuildContext context) {
    final theme = Theme.of(context);
    final request = _request;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('قرار المرشد', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            TextField(
              key: const Key('advisor-note'),
              controller: _note,
              minLines: 2,
              maxLines: 4,
              onChanged: (_) {
                if (_noteError != null) setState(() => _noteError = null);
              },
              decoration: InputDecoration(
                labelText: 'ملاحظة للطالب',
                helperText: 'اختيارية عند الموافقة، ومطلوبة عند الرفض',
                errorText: _noteError,
              ),
            ),
            const SizedBox(height: 12),
            if (request.graduationExtraAllowed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(Icons.school_outlined,
                        size: 18, color: UiStatus.approved.color(context)),
                    const SizedBox(width: 8),
                    const Expanded(
                        child: Text('سمحت بمادة إضافية للتخرج لهذا الطالب')),
                  ],
                ),
              )
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('allow-extra'),
                  onPressed: _busy ? null : _allowExtra,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('السماح بمادة إضافية للتخرج'),
                ),
              ),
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
                        : const Icon(Icons.check),
                    label: const Text('موافقة'),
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
    final theme = Theme.of(context);
    final notes = [
      if (request.advisorNote != null) ('ملاحظتك', request.advisorNote!),
      if (request.coordinatorNote != null) ('ملاحظة المنسق', request.coordinatorNote!),
    ];
    if (notes.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, text) in notes)
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '$label: ',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  TextSpan(text: text),
                ]),
                style: theme.textTheme.bodyMedium,
              ),
          ],
        ),
      ),
    );
  }
}
