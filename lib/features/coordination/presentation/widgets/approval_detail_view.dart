import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../registration/data/registration.dart';
import '../../../registration/data/review_request.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../../registration/presentation/widgets/review_request_parts.dart';
import '../../providers/coordination_providers.dart';
import '../../../../core/l10n/l10n.dart';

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
    if (!mounted) return;
    setState(() => _busy = true);
    final ok = await runRegistrationAction(context,
        action: action, successMessage: successMessage);
    if (!mounted) return;
    if (ok) _note.clear();
    setState(() => _busy = false);
  }

  Future<void> _approve() async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.approveRegistration,
      message: context.l10n.sRegistrationCoursesCreditsWill(_request.fullName, _request.items.length, _request.totalCredits),
      confirmLabel: context.l10n.approve2,
    );
    if (!confirmed) return;
    final note = _note.text.trim();
    await _run(
      () => ref
          .read(coordinationActionsProvider)
          .approve(_request.requestId, note: note.isEmpty ? null : note),
      l10n.sRegistrationWasApproved(_request.fullName),
    );
  }

  Future<void> _reject() async {
    final l10n = context.l10n;
    final note = _note.text.trim();
    if (note.isEmpty) {
      setState(() => _noteError = context.l10n.writeTheReasonForRejection);
      return;
    }
    setState(() => _noteError = null);
    final confirmed = await confirmAction(
      context,
      title: context.l10n.rejectTheRequest,
      message: context.l10n.sRequestWillBeRejected(_request.fullName),
      confirmLabel: context.l10n.reject,
      destructive: true,
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(coordinationActionsProvider).reject(_request.requestId, note: note),
      l10n.theRequestWasRejectedAnd,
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
        RequestNotesCard(request),
        const SizedBox(height: 16),
        Text(context.l10n.requestedCourses, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (request.items.isEmpty)
          Text(context.l10n.thereAreNoCoursesIn,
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
            label: Text(context.l10n.viewTheStudentsStudyPlan),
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
            Text(context.l10n.approvalDecision, style: theme.textTheme.titleSmall),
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
                labelText: context.l10n.noteToTheStudent,
                helperText: context.l10n.optionalWhenApprovingRequiredWhen2,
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
                    label: Text(context.l10n.approve2),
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
                    label: Text(context.l10n.reject),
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
            TextSpan(
                text: context.l10n.yourNote2,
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
                Text(context.l10n.academicAdvisor2(request.advisorName ?? ''),
                    key: const Key('advisor-name'),
                    style: theme.textTheme.titleSmall),
              if (request.advisorNote != null) ...[
                const SizedBox(height: 4),
                Text(context.l10n.theirNote(request.advisorNote ?? ''), style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
