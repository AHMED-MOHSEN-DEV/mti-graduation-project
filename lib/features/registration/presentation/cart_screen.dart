import 'package:flutter/material.dart';

import '../../../core/theme/brand.dart';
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
import '../../../core/l10n/l10n.dart';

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
    await runRegistrationAction(
      context,
      action: action,
      successMessage: successMessage,
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _remove(Registration registration, CartItem item) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: item.isEnrolled
          ? context.l10n.deleteAnApprovedCourse
          : context.l10n.removeFromTheRequest,
      message: item.isEnrolled
          ? context.l10n.isAnApprovedCourseIn(item.title)
          : registration.isSubmitted
          ? context.l10n.willBeDeletedAndYour(item.title)
          : context.l10n.willBeRemovedFromThe2(item.title),
      confirmLabel: context.l10n.delete,
      destructive: true,
    );
    if (!confirmed) return;
    await _run(
      () =>
          ref.read(registrationActionsProvider).removeCourse(item.enrollmentId),
      l10n.wasRemovedFromTheRequest(item.code),
    );
  }

  Future<void> _submit(Registration registration) async {
    final l10n = context.l10n;
    // مبيتعملش dispose هنا: الحوار لسه بيقفل وبيستخدمه
    final noteController = TextEditingController(
      text: registration.request?.studentNote ?? '',
    );
    // المعيد اللي هيراجع الطلب: اللي راجعه قبل كده، أو الوحيد المتاح
    final assistants = ref.read(myAssistantsProvider).value ?? const [];
    String? assistantId = assistants
        .where((a) => a.id == registration.request?.assistantId)
        .firstOrNull
        ?.id;
    if (assistants.length == 1) assistantId = assistants.single.id;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.sendTheRequestToThe,
      message: context.l10n.coursesCreditsWillBeSent(
        registration.items.length,
        registration.totalCredits,
      ),
      confirmLabel: context.l10n.send,
      extra: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (assistants.isNotEmpty) ...[
            StatefulBuilder(
              builder: (context, setLocal) => DropdownButtonFormField<String>(
                key: const Key('request-assistant'),
                initialValue: assistantId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.l10n.assistantToReview,
                  hintText: context.l10n.chooseAnAssistant,
                ),
                items: [
                  for (final a in assistants)
                    DropdownMenuItem(value: a.id, child: Text(a.fullName)),
                ],
                onChanged: (v) => setLocal(() => assistantId = v),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const Key('request-note'),
            controller: noteController,
            maxLength: 500,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: context.l10n.noteToTheAdvisorOptional,
              hintText: context.l10n.noteToTheAdvisorHint,
            ),
          ),
        ],
      ),
    );
    final note = noteController.text.trim();
    if (!confirmed) return;
    await _run(
      () => ref
          .read(registrationActionsProvider)
          .submitRequest(
            note: note.isEmpty ? null : note,
            assistantId: assistantId,
          ),
      l10n.theRequestWasSentTo,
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
    final banner =
        request == null ||
            (request.status == RequestStatus.draft &&
                registration.items.isEmpty)
        ? null
        : _RequestBanner(
            request,
            toAssistant: (ref.watch(myAssistantsProvider).value ?? const []).isNotEmpty,
          );

    if (registration.items.isEmpty) {
      return Column(
        children: [
          if (banner != null)
            Padding(padding: const EdgeInsets.all(16), child: banner),
          Expanded(
            child: EmptyView(
              icon: Icons.assignment_outlined,
              title: context.l10n.youHaventChosenCoursesYet,
              message: context.l10n.addTheCoursesYouWant,
              action: FilledButton.icon(
                onPressed: () => context.go('/student/courses'),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(context.l10n.browseCourses),
              ),
            ),
          ),
        ],
      );
    }

    final summary = _Summary(
      registration: registration,
      busy: _busy,
      toAssistant: (ref.watch(myAssistantsProvider).value ?? const []).isNotEmpty,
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
  const _RequestBanner(this.request, {this.toAssistant = false});

  final RegistrationRequest request;

  /// برنامج الطالب ليه معيدين: الطلب بيروح للمعيد الأول.
  final bool toAssistant;

  String _description(RequestStatus status) => switch (status) {
    RequestStatus.draft => toAssistant
        ? tr.yourRequestHasntBeenSentToAssistant
        : tr.yourRequestHasntBeenSent,
    RequestStatus.pendingAssistant => tr.yourRequestIsWithTheAssistant,
    RequestStatus.pendingAdvisor => tr.yourRequestWasSentAnd,
    RequestStatus.pendingCoordinator => tr.theAcademicAdvisorApprovedYour,
    RequestStatus.approved => tr.yourRegistrationForThisSemester,
    RequestStatus.rejected => tr.yourRequestWasRejectedYou,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = request.status.uiStatus;
    final color = status.color(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: ShapeDecoration(
        color: status.background(context),
        shape: Brand.shape(
          side: BorderSide(color: color.withValues(alpha: 0.4)),
        ),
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
                Text(
                  request.returnedByAssistant
                      ? context.l10n.returnedByTheAssistant
                      : _description(request.status),
                ),
                if (request.assistantNote != null)
                  _Note(
                    request.assistantName == null
                        ? context.l10n.assistantsNote
                        : '${context.l10n.assistantsNote} (${request.assistantName})',
                    request.assistantNote!,
                  ),
                if (request.advisorNote != null)
                  _Note(context.l10n.advisorsNote, request.advisorNote!),
                if (request.coordinatorNote != null)
                  _Note(
                    context.l10n.coordinatorsNote,
                    request.coordinatorNote!,
                  ),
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
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: text),
          ],
        ),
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
    final meta = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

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
                        if (item.isImprovement)
                          TagBadge(context.l10n.improvement),
                        Text(creditsLabel(item.credits), style: meta),
                        Text(
                          context.l10n.section3(item.sectionNo),
                          style: meta,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    MeetingsList(item.meetings),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.deleteTheCourse,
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
    this.toAssistant = false,
  });

  final Registration registration;
  final bool busy;
  final VoidCallback onSubmit;

  /// فيه معيدين لبرنامج الطالب: الطلب بيروح للمعيد الأول.
  final bool toAssistant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = registration.totalCredits;
    final max = registration.maxCredits;
    final over = max != null && total > max;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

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
                  value: (total / max).clamp(0, 1),
                  minHeight: 8,
                  color: over ? UiStatus.warning.color(context) : null,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              context.l10n.numberOfCourses(registration.items.length),
              style: muted,
            ),
            if (registration.request?.graduationExtraAllowed ?? false) ...[
              const SizedBox(height: 4),
              Text(context.l10n.youreAllowedOneExtraCourse, style: muted),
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
              label: Text(
                toAssistant
                    ? context.l10n.sendToTheAssistant
                    : context.l10n.sendToTheAdvisor,
              ),
            ),
            if (!registration.canSubmit) ...[
              const SizedBox(height: 6),
              Text(
                registration.request?.status == RequestStatus.approved
                    ? context.l10n.yourRegistrationIsApproved
                    : context.l10n.theRequestHasAlreadyBeen,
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
