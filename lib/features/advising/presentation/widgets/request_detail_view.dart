import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../courses/presentation/widgets/meetings_list.dart';
import '../../../registration/data/registration.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../data/advising_models.dart';
import '../../providers/advising_providers.dart';

/// طلب تسجيل لطالب: بياناته ومواده والساعات، وقرار المرشد (موافقة / رفض بملاحظة).
/// بيتعرض جنب القائمة على الديسكتوب، وكصفحة على الموبايل.
class RequestDetailView extends ConsumerStatefulWidget {
  const RequestDetailView({super.key, required this.request});

  final AdvisorRequest request;

  @override
  ConsumerState<RequestDetailView> createState() => _RequestDetailViewState();
}

class _RequestDetailViewState extends ConsumerState<RequestDetailView> {
  final _note = TextEditingController();
  bool _busy = false;
  String? _noteError;

  AdvisorRequest get _request => widget.request;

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
        _StudentHeader(request),
        const SizedBox(height: 12),
        _StatusBanner(request),
        const SizedBox(height: 16),
        _CreditsCard(request),
        const SizedBox(height: 16),
        Text('المواد المطلوبة', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (request.items.isEmpty)
          Text('لا توجد مواد في هذا الطلب',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant))
        else
          for (final item in request.items) _ItemCard(item),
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

class _StudentHeader extends StatelessWidget {
  const _StudentHeader(this.request);

  final AdvisorRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CourseHeading(code: request.universityCode, title: request.fullName, large: true),
        const SizedBox(height: 4),
        Text(request.programName, style: muted),
        const SizedBox(height: 12),
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [
            _Stat('المعدل التراكمي', request.gpa?.toStringAsFixed(2) ?? '—'),
            _Stat('الساعات المجتازة',
                '${request.earnedCredits} من ${request.programCredits}'),
            _Stat('المستوى', levelLabel(request.level)),
          ],
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner(this.request);

  final AdvisorRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = request.status.uiStatus;
    final color = status.color(context);
    final submitted = request.submittedAt;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: status.background(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(status.icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(advisorStatusLabel(request.status),
                    style: theme.textTheme.titleSmall?.copyWith(color: color)),
                Text(
                  [
                    'فصل ${request.semesterLabel}',
                    if (submitted != null) 'أُرسل في ${formatDate(submitted)}',
                    if (request.addDeadline != null && request.isPending)
                      'آخر موعد للإضافة ${formatDate(request.addDeadline!)}',
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditsCard extends StatelessWidget {
  const _CreditsCard(this.request);

  final AdvisorRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = request.totalCredits;
    final max = request.maxCredits;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('إجمالي الساعات', style: theme.textTheme.titleSmall)),
                Text(
                  max == null ? '$total' : '$total من $max',
                  key: const Key('request-credits'),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            if (max != null && max > 0) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (total / max).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  color: request.overLimit ? UiStatus.warning.color(context) : null,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              [
                '${request.items.length} مواد',
                if (request.overLimit) 'أعلى من الحد الأقصى المسموح',
                if (request.graduationExtraAllowed) 'مادة إضافية للتخرج مسموحة',
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: request.overLimit
                    ? UiStatus.warning.color(context)
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard(this.item);

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CourseHeading(code: item.code, title: item.title),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (item.status == 'rejected')
                  const StatusBadge(UiStatus.rejected, label: 'مرفوضة')
                else if (item.isEnrolled)
                  const StatusBadge(UiStatus.approved),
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
    );
  }
}
