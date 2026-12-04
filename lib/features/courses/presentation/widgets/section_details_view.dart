import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../../registration/providers/registration_providers.dart';
import '../../data/offered_section.dart';
import 'meetings_list.dart';
import '../../../../core/l10n/l10n.dart';

/// تفاصيل السكشن. بتتعرض كصفحة على الموبايل، وجنب القائمة على الديسكتوب.
class SectionDetailsView extends ConsumerStatefulWidget {
  const SectionDetailsView({super.key, required this.section});

  final OfferedSection section;

  @override
  ConsumerState<SectionDetailsView> createState() => _SectionDetailsViewState();
}

class _SectionDetailsViewState extends ConsumerState<SectionDetailsView> {
  bool _busy = false;

  OfferedSection get _section => widget.section;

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

  Future<void> _add() async {
    final l10n = context.l10n;
    final registration = ref.read(registrationProvider).value;
    if (registration?.isSubmitted ?? false) {
      final confirmed = await confirmAction(
        context,
        title: context.l10n.editASubmittedRequest,
        message: context.l10n.addingACourseWillReturn,
        confirmLabel: context.l10n.add,
      );
      if (!confirmed) return;
    }
    await _run(
      () => ref.read(registrationActionsProvider).addCourse(_section.sectionId),
      l10n.wasAddedToTheRegistration(_section.code),
    );
  }

  Future<void> _joinWaitlist() => _run(
    () =>
        ref.read(registrationActionsProvider).joinWaitlist(_section.sectionId),
    context.l10n.youJoinedTheWaitlist,
  );

  Future<void> _removeFromCart(int enrollmentId) => _run(
    () => ref.read(registrationActionsProvider).removeCourse(enrollmentId),
    context.l10n.wasRemovedFromTheRequest(_section.code),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final section = _section;
    final status = section.uiStatus;

    // على الموبايل زرار الإضافة ثابت تحت (مكان الإبهام)، وعلى الديسكتوب آخر التفاصيل
    final pinned = context.isMobile;
    final details = ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CourseHeading(code: section.code, title: section.title, large: true),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            StatusBadge(status, label: section.statusLabel),
            if (section.alreadyPassed) TagBadge(context.l10n.improvement),
            if (section.onWaitlist)
              StatusBadge(
                UiStatus.warning,
                label: context.l10n.onTheWaitlist,
                showIcon: false,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          [
            creditsLabel(section.credits),
            context.l10n.section3(section.sectionNo),
            section.requirement == 'elective'
                ? context.l10n.elective
                : context.l10n.compulsory,
            if (section.electiveGroup != null) section.electiveGroup!,
            if (section.groupName != null)
              context.l10n.sectionGroup(section.groupName!),
          ].join(' · '),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (section.alreadyPassed) ...[
          const SizedBox(height: 8),
          Text(
            context.l10n.youHaveAlreadyPassedThis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        _SectionTitle(context.l10n.prerequisites2),
        if (section.prerequisites.isEmpty)
          Text(
            context.l10n.noPrerequisites2,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          for (final p in section.prerequisites) _PrerequisiteRow(p),
        _SectionTitle(context.l10n.meetings),
        MeetingsList(section.meetings),
        if (!section.isMine && section.meetings.isNotEmpty) ...[
          const SizedBox(height: 8),
          _ConflictLine(section),
        ],
        _SectionTitle(context.l10n.seats),
        ClipRect(
          child: LinearProgressIndicator(
            value: section.capacity == 0
                ? 0
                : section.enrolledCount / section.capacity,
            minHeight: 8,
            color: section.remainingSeats == 0
                ? UiStatus.warning.color(context)
                : null,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          section.remainingSeats == 0
              ? context.l10n.theSectionIsFullOf(
                  section.enrolledCount,
                  section.capacity,
                )
              : context.l10n.leftOf(
                  seatsLabel(section.remainingSeats),
                  section.enrolledCount,
                  section.capacity,
                ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (!pinned) ...[
          const SizedBox(height: 24),
          ..._actions(context),
        ],
      ],
    );
    if (!pinned) return details;
    return Column(
      children: [
        Expanded(child: details),
        DecoratedBox(
          key: const Key('section-actions-bar'),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: context.brand.hairline)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: _actions(context),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _actions(BuildContext context) {
    final section = _section;
    const size = Size.fromHeight(48);
    final spinner = _busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : null;

    if (section.myStatus == 'enrolled') {
      return [
        FilledButton.icon(
          onPressed: null,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: const Icon(Icons.verified_outlined),
          label: Text(context.l10n.approved),
        ),
      ];
    }

    if (section.myStatus == 'requested') {
      final item = ref
          .watch(registrationProvider)
          .value
          ?.itemForSection(section.sectionId);
      return [
        FilledButton.tonalIcon(
          onPressed: null,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: const Icon(Icons.assignment_outlined),
          label: Text(context.l10n.selected),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy || item == null
              ? null
              : () => _removeFromCart(item.enrollmentId),
          style: OutlinedButton.styleFrom(
            minimumSize: size,
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: spinner ?? const Icon(Icons.delete_outline),
          label: Text(context.l10n.removeFromTheRequest),
        ),
      ];
    }

    if (section.canAdd) {
      return [
        FilledButton.icon(
          onPressed: _busy ? null : _add,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: spinner ?? const Icon(Icons.add_task),
          label: Text(context.l10n.addToTheRequest),
        ),
      ];
    }

    if (section.isFull) {
      return [
        FilledButton.tonalIcon(
          onPressed: _busy || section.onWaitlist ? null : _joinWaitlist,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: spinner ?? const Icon(Icons.playlist_add),
          label: Text(
            section.onWaitlist
                ? context.l10n.youAreOnTheWaitlist
                : context.l10n.joinTheWaitlist,
          ),
        ),
        const SizedBox(height: 8),
        _Reason(
          section.onWaitlist
              ? context.l10n.theCourseWillBeAdded
              : rejectionMessage(section.eligibility),
          section.uiStatus,
        ),
      ];
    }

    return [
      FilledButton.icon(
        onPressed: null,
        style: FilledButton.styleFrom(minimumSize: size),
        icon: const Icon(Icons.lock_outline),
        label: Text(context.l10n.addToTheRequest),
      ),
      const SizedBox(height: 8),
      _Reason(rejectionMessage(section.eligibility), section.uiStatus),
    ];
  }
}

/// هل مواعيد الشعبة بتتعارض مع اللي في طلب الطالب، ومع إيه بالظبط (من الداتابيز).
class _ConflictLine extends StatelessWidget {
  const _ConflictLine(this.section);

  final OfferedSection section;

  @override
  Widget build(BuildContext context) {
    final status = section.hasConflict ? UiStatus.warning : UiStatus.available;
    final color = status.color(context);
    return Row(
      key: Key(
        section.hasConflict ? 'details-conflict' : 'details-no-conflict',
      ),
      children: [
        Icon(
          section.hasConflict
              ? Icons.warning_amber_rounded
              : Icons.check_circle_outline,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            section.hasConflict
                ? context.l10n.conflictsWithCourses(
                    section.conflictsWith.join(context.l10n.csvListJoin),
                  )
                : context.l10n.noConflictWithRequest,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _PrerequisiteRow extends StatelessWidget {
  const _PrerequisiteRow(this.prerequisite);

  final Prerequisite prerequisite;

  @override
  Widget build(BuildContext context) {
    final status = prerequisite.passed ? UiStatus.available : UiStatus.rejected;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            prerequisite.passed ? Icons.check_circle : Icons.cancel,
            size: 20,
            color: status.color(context),
            semanticLabel: prerequisite.passed
                ? context.l10n.passed2
                : context.l10n.notPassed,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CourseHeading(
              code: prerequisite.code,
              title: prerequisite.title,
            ),
          ),
        ],
      ),
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason(this.text, this.status);

  final String text;
  final UiStatus status;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: status.color(context),
      fontWeight: FontWeight.w500,
    ),
  );
}
