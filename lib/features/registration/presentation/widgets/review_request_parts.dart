import 'package:flutter/material.dart';

import '../../../../core/theme/brand.dart';

import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../courses/presentation/widgets/meetings_list.dart';
import '../../data/registration.dart';
import '../../data/review_request.dart';
import '../../../../core/l10n/l10n.dart';

/// أجزاء شاشة مراجعة طلب التسجيل، مشتركة بين المرشد والمنسق:
/// بيانات الطالب، حالة الطلب، الساعات، والمواد.

class RequestStudentHeader extends StatelessWidget {
  const RequestStudentHeader(this.request, {super.key});

  final ReviewRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CourseHeading(
          code: request.universityCode,
          title: request.fullName,
          large: true,
        ),
        const SizedBox(height: 4),
        Text(request.programName, style: muted),
        const SizedBox(height: 12),
        Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [
            _Stat(
              context.l10n.cumulativeGpa,
              request.gpa?.toStringAsFixed(2) ?? '—',
            ),
            _Stat(
              context.l10n.creditsEarned,
              context.l10n.of6(request.earnedCredits, request.programCredits),
            ),
            _Stat(context.l10n.level, levelLabel(request.level)),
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
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class RequestStatusBanner extends StatelessWidget {
  const RequestStatusBanner(
    this.request, {
    super.key,
    required this.statusLabel,
  });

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
      decoration: ShapeDecoration(
        color: status.background(context),
        shape: Brand.shape(
          side: BorderSide(color: color.withValues(alpha: 0.4)),
        ),
      ),
      child: Row(
        children: [
          Icon(status.icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusLabel(request.status),
                  style: theme.textTheme.titleSmall?.copyWith(color: color),
                ),
                Text(
                  [
                    context.l10n.semester2(request.semesterLabel),
                    if (submitted != null)
                      context.l10n.sentOn(formatDate(submitted)),
                    if (request.addDeadline != null && request.isPending)
                      context.l10n.addDeadline3(
                        formatDate(request.addDeadline!),
                      ),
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
                Expanded(
                  child: Text(
                    context.l10n.totalCredits,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  max == null ? '$total' : context.l10n.of4(total, max),
                  key: const Key('request-credits'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (max != null && max > 0) ...[
              const SizedBox(height: 10),
              ClipRect(
                child: LinearProgressIndicator(
                  value: (total / max).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  color: request.overLimit
                      ? UiStatus.warning.color(context)
                      : null,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              [
                context.l10n.courses3(request.items.length),
                if (request.overLimit) context.l10n.aboveTheMaximumAllowed,
                if (request.graduationExtraAllowed)
                  context.l10n.anExtraCourseForGraduation2,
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
    final meta = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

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
                  StatusBadge(UiStatus.rejected, label: context.l10n.rejected2)
                else if (item.isEnrolled)
                  const StatusBadge(UiStatus.approved),
                if (item.isImprovement) TagBadge(context.l10n.improvement),
                Text(creditsLabel(item.credits), style: meta),
                Text(context.l10n.section3(item.sectionNo), style: meta),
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

/// ملاحظة الطالب والملاحظات المحسوبة على الطلب (`_request_notes`)، عشان المرشد والمنسق يقرروا.
class RequestNotesCard extends StatelessWidget {
  const RequestNotesCard(this.request, {super.key});

  final ReviewRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = request.studentNote;

    return Card(
      key: const Key('request-notes'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (note != null) ...[
              Text(
                context.l10n.studentsNoteOnRequest,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: Brand.tint(UiStatus.inCart.color(context)),
                child: Text(note, key: const Key('student-note')),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              context.l10n.notesOnTheRequest,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            if (request.notes.isEmpty)
              _NoteLine(
                status: UiStatus.available,
                text: context.l10n.noNotesOnTheRequest,
              )
            else
              for (final n in request.notes)
                _NoteLine(
                  status: n.kind.isConcern ? UiStatus.warning : UiStatus.inCart,
                  text: requestNoteText(context, n),
                ),
          ],
        ),
      ),
    );
  }
}

/// نص الملاحظة المحسوبة بلغة المستخدم.
String requestNoteText(BuildContext context, RequestNote n) {
  final l10n = context.l10n;
  final codes = n.codes.join('، ');
  String fmt(num? v) => v == null
      ? '-'
      : v == v.roundToDouble()
      ? v.toInt().toString()
      : v.toStringAsFixed(2);
  return switch (n.kind) {
    RequestNoteKind.overLimit => l10n.requestNoteOverLimit(fmt(n.a), fmt(n.b)),
    RequestNoteKind.belowMin => l10n.requestNoteBelowMin(fmt(n.a), fmt(n.b)),
    RequestNoteKind.improvement => l10n.requestNoteImprovement(codes),
    RequestNoteKind.retake => l10n.requestNoteRetake(codes),
    RequestNoteKind.failedNotRegistered => l10n.requestNoteFailedNotRegistered(
      codes,
    ),
    RequestNoteKind.skippedCompulsory => l10n.requestNoteSkippedCompulsory(
      codes,
    ),
    RequestNoteKind.lowGpa => l10n.requestNoteLowGpa(fmt(n.a), fmt(n.b)),
    RequestNoteKind.warnings => l10n.requestNoteWarnings(fmt(n.a)),
    RequestNoteKind.mayGraduate => l10n.requestNoteMayGraduate(
      fmt(n.a),
      fmt(n.b),
    ),
    RequestNoteKind.assistant => l10n.requestNoteAssistant(n.name ?? '', n.text ?? ''),
    RequestNoteKind.unknown => codes,
  };
}

class _NoteLine extends StatelessWidget {
  const _NoteLine({required this.status, required this.text});

  final UiStatus status;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = status.color(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            status == UiStatus.warning
                ? Icons.error_outline
                : status == UiStatus.available
                ? Icons.check_circle_outline
                : Icons.info_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
