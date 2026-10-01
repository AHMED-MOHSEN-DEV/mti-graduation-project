import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../../registration/providers/registration_providers.dart';
import '../../data/offered_section.dart';
import 'meetings_list.dart';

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
    await runRegistrationAction(context,
        action: action, successMessage: successMessage);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _add() async {
    final registration = ref.read(registrationProvider).value;
    if (registration?.isSubmitted ?? false) {
      final confirmed = await confirmAction(
        context,
        title: 'تعديل طلب مُرسل',
        message: 'إضافة مادة ستعيد طلبك إلى مسودة، '
            'وستحتاج إلى إرساله للمرشد الأكاديمي مرة أخرى.',
        confirmLabel: 'إضافة',
      );
      if (!confirmed) return;
    }
    await _run(
      () => ref.read(registrationActionsProvider).addCourse(_section.sectionId),
      'تمت إضافة ${_section.code} إلى السلة',
    );
  }

  Future<void> _joinWaitlist() => _run(
        () => ref
            .read(registrationActionsProvider)
            .joinWaitlist(_section.sectionId),
        'تم انضمامك إلى قائمة الانتظار',
      );

  Future<void> _removeFromCart(int enrollmentId) => _run(
        () => ref.read(registrationActionsProvider).removeCourse(enrollmentId),
        'تم حذف ${_section.code} من السلة',
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final section = _section;
    final status = section.uiStatus;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CourseHeading(code: section.code, title: section.title, large: true),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            StatusBadge(status, label: section.statusLabel),
            if (section.alreadyPassed) const TagBadge('تحسين'),
            if (section.onWaitlist)
              const StatusBadge(UiStatus.warning,
                  label: 'في قائمة الانتظار', showIcon: false),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          [
            creditsLabel(section.credits),
            'مجموعة ${section.sectionNo}',
            section.requirement == 'elective' ? 'اختيارية' : 'إجبارية',
            if (section.electiveGroup != null) section.electiveGroup!,
          ].join(' · '),
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (section.alreadyPassed) ...[
          const SizedBox(height: 8),
          Text(
            'سبق لك النجاح في هذه المادة، وتسجيلها سيكون للتحسين '
            '(يُحتسب التقدير الأعلى).',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const _SectionTitle('المتطلبات السابقة'),
        if (section.prerequisites.isEmpty)
          Text('لا توجد متطلبات سابقة',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant))
        else
          for (final p in section.prerequisites) _PrerequisiteRow(p),
        const _SectionTitle('المواعيد'),
        MeetingsList(section.meetings),
        const _SectionTitle('الأماكن'),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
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
              ? 'المجموعة مكتملة (${section.enrolledCount} من ${section.capacity})'
              : 'متبقي ${seatsLabel(section.remainingSeats)} '
                  '(${section.enrolledCount} من ${section.capacity})',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        ..._actions(context),
      ],
    );
  }

  List<Widget> _actions(BuildContext context) {
    final section = _section;
    const size = Size.fromHeight(48);
    final spinner = _busy
        ? const SizedBox.square(
            dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
        : null;

    if (section.myStatus == 'enrolled') {
      return [
        FilledButton.icon(
          onPressed: null,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: const Icon(Icons.verified_outlined),
          label: const Text('معتمدة'),
        ),
      ];
    }

    if (section.myStatus == 'requested') {
      final item =
          ref.watch(registrationProvider).value?.itemForSection(section.sectionId);
      return [
        FilledButton.tonalIcon(
          onPressed: null,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: const Icon(Icons.shopping_cart_outlined),
          label: const Text('في السلة'),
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
          label: const Text('حذف من السلة'),
        ),
      ];
    }

    if (section.canAdd) {
      return [
        FilledButton.icon(
          onPressed: _busy ? null : _add,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: spinner ?? const Icon(Icons.add_shopping_cart),
          label: const Text('أضف للسلة'),
        ),
      ];
    }

    if (section.isFull) {
      return [
        FilledButton.tonalIcon(
          onPressed: _busy || section.onWaitlist ? null : _joinWaitlist,
          style: FilledButton.styleFrom(minimumSize: size),
          icon: spinner ?? const Icon(Icons.playlist_add),
          label: Text(section.onWaitlist
              ? 'أنت في قائمة الانتظار'
              : 'انضم لقائمة الانتظار'),
        ),
        const SizedBox(height: 8),
        _Reason(
          section.onWaitlist
              ? 'ستُضاف المادة إلى طلبك تلقائيًا عند توفر مكان'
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
        label: const Text('أضف للسلة'),
      ),
      const SizedBox(height: 8),
      _Reason(rejectionMessage(section.eligibility), section.uiStatus),
    ];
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
    final status =
        prerequisite.passed ? UiStatus.available : UiStatus.rejected;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            prerequisite.passed ? Icons.check_circle : Icons.cancel,
            size: 20,
            color: status.color(context),
            semanticLabel: prerequisite.passed ? 'تم اجتيازها' : 'لم تُجتز',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CourseHeading(
                code: prerequisite.code, title: prerequisite.title),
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
