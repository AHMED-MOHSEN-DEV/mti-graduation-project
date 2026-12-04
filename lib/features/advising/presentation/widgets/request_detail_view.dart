import '../../../registration/data/review_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/status_style.dart';
import '../../../registration/presentation/widgets/review_request_parts.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../providers/advising_providers.dart';
import '../../../../core/l10n/l10n.dart';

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

  bool get _assistant => ref.watch(isAssistantProvider);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<String> Function() action,
    String successMessage,
  ) async {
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
      title: context.l10n.approveTheRequest,
      message: context.l10n.sRequestCreditsWillBe(_request.fullName, _request.totalCredits),
      confirmLabel: context.l10n.approve,
    );
    if (!confirmed) return;
    final note = _note.text.trim();
    await _run(
      () => ref
          .read(advisingActionsProvider)
          .approve(_request.requestId, note: note.isEmpty ? null : note),
      l10n.approvedAndSentToThe,
    );
  }

  Future<void> _reject() async {
    final l10n = context.l10n;
    final note = _note.text.trim();
    if (note.isEmpty) {
      // السبب بيوصل للطالب، فمطلوب عشان يعرف يعدّل طلبه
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
      () => ref.read(advisingActionsProvider).reject(_request.requestId, note: note),
      l10n.theRequestWasRejectedAnd,
    );
  }

  Future<void> _allowExtra() async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.extraCourseForGraduation,
      message: context.l10n.willBeAllowedOneExtra(_request.fullName),
      confirmLabel: context.l10n.allow,
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(advisingActionsProvider).allowGraduationExtra(_request.requestId),
      l10n.anExtraCourseForGraduation,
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
        RequestStatusBanner(
          request,
          statusLabel: _assistant ? assistantStatusLabel : advisorStatusLabel,
        ),
        const SizedBox(height: 16),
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
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('open-student'),
            onPressed: () => context.push(
                '${_assistant ? '/assistant' : '/advisor'}/student/${request.studentId}'),
            icon: const Icon(Icons.account_tree_outlined),
            label: Text(context.l10n.viewTheStudentsStudyPlan),
          ),
        ),
        const SizedBox(height: 8),
        if (request.isPending && _assistant)
          _assistantDecision(context)
        else if (request.isPending)
          _decision(context)
        else
          _decided(context),
      ],
    );
  }

  Future<void> _forward() async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l10n.forwardToAdvisor,
      message: l10n.forwardConfirm(_request.fullName),
      confirmLabel: l10n.forwardToAdvisor,
    );
    if (!confirmed) return;
    final note = _note.text.trim();
    await _run(
      () => ref
          .read(advisingActionsProvider)
          .approve(_request.requestId, note: note.isEmpty ? null : note),
      l10n.forwardedToAdvisor,
    );
  }

  Future<void> _returnToStudent() async {
    final l10n = context.l10n;
    final note = _note.text.trim();
    if (note.isEmpty) {
      setState(() => _noteError = l10n.writeWhatToFix);
      return;
    }
    setState(() => _noteError = null);
    final confirmed = await confirmAction(
      context,
      title: l10n.returnToStudent,
      message: l10n.returnConfirm(_request.fullName),
      confirmLabel: l10n.returnToStudent,
    );
    if (!confirmed) return;
    await _run(
      () => ref.read(advisingActionsProvider).reject(_request.requestId, note: note),
      l10n.returnedWithYourNote,
    );
  }

  /// المعيد: يبعته للمرشد أو يرجّعه للطالب بملاحظة.
  Widget _assistantDecision(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.assistantsDecision, style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            TextField(
              key: const Key('assistant-note'),
              controller: _note,
              minLines: 2,
              maxLines: 4,
              onChanged: (_) {
                if (_noteError != null) setState(() => _noteError = null);
              },
              decoration: InputDecoration(
                labelText: context.l10n.assistantNoteField,
                helperText: context.l10n.assistantNoteHelper,
                helperMaxLines: 2,
                errorText: _noteError,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('forward'),
                    style: AppTheme.primaryAction(context),
                    onPressed: _busy ? null : _forward,
                    icon: const Icon(Icons.send_outlined),
                    label: Text(context.l10n.forwardToAdvisor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('return'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: _busy ? null : _returnToStudent,
                    icon: const Icon(Icons.undo),
                    label: Text(context.l10n.returnToStudent),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
            Text(context.l10n.advisorsDecision, style: theme.textTheme.titleSmall),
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
                labelText: context.l10n.noteToTheStudent,
                helperText: context.l10n.optionalWhenApprovingRequiredWhen,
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
                    Expanded(
                        child: Text(context.l10n.iAllowedAnExtraCourse)),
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
                  label: Text(context.l10n.allowAnExtraCourseFor),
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
                    label: Text(context.l10n.approve),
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
    final theme = Theme.of(context);
    final notes = [
      if (request.advisorNote != null) (context.l10n.yourNote, request.advisorNote!),
      if (request.coordinatorNote != null) (context.l10n.coordinatorsNote, request.coordinatorNote!),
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
