import 'package:flutter/material.dart';

import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../courses/presentation/widgets/meetings_list.dart';
import '../../data/registration.dart';
import '../../data/review_request.dart';

/// أجزاء شاشة مراجعة طلب التسجيل، مشتركة بين المرشد والمنسق:
/// بيانات الطالب، حالة الطلب، الساعات، والمواد.

class RequestStudentHeader extends StatelessWidget {
  const RequestStudentHeader(this.request, {super.key});

  final ReviewRequest request;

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

class RequestStatusBanner extends StatelessWidget {
  const RequestStatusBanner(this.request, {super.key, required this.statusLabel});

  final ReviewRequest request;

  /// نص الحالة من وجهة نظر الدور اللي بيراجع (المرشد أو المنسق).
  final String Function(RequestStatus status) statusLabel;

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
                Text(statusLabel(request.status),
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

class RequestCreditsCard extends StatelessWidget {
  const RequestCreditsCard(this.request, {super.key});

  final ReviewRequest request;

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

class RequestItemCard extends StatelessWidget {
  const RequestItemCard(this.item, {super.key});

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
