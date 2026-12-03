import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/course_heading.dart';
import '../../../courses/data/plan_course.dart';
import '../../data/grade_models.dart';
import '../../providers/admin_providers.dart';

/// رصد درجات فصل كامل لطالب: فصل واحد، وتقدير قدام كل مادة درسها فيه.
/// بيستخدمه الأدمن لإدخال السجل القديم للطالب يدويًا. بيرجّع true لو الدرجات اتسجلت.
Future<bool> showSemesterGradesDialog(
  BuildContext context, {
  required String studentId,
  required List<PlanCourse> courses,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => SemesterGradesDialog(studentId: studentId, courses: courses),
    ) ??
    false;

class SemesterGradesDialog extends ConsumerStatefulWidget {
  const SemesterGradesDialog({super.key, required this.studentId, required this.courses});

  final String studentId;
  final List<PlanCourse> courses;

  @override
  ConsumerState<SemesterGradesDialog> createState() => _SemesterGradesDialogState();
}

class _SemesterGradesDialogState extends ConsumerState<SemesterGradesDialog> {
  int? _semesterId;
  bool _onlyRemaining = true;

  /// مكان في الخطة (سنة، ترم) لتصفية المواد. null = كل الخطة.
  (int?, int?)? _slot;
  String _query = '';
  bool _busy = false;

  /// المادة ← التقدير المختار.
  final _grades = <int, String>{};

  /// المادة ← كود رفضها من آخر محاولة حفظ.
  Map<int, String> _failed = {};

  List<(int?, int?)> get _slots {
    final slots = {for (final c in widget.courses) (c.planYear, c.planTerm)}.toList()
      ..sort((a, b) {
        final y = (a.$1 ?? 99).compareTo(b.$1 ?? 99);
        return y != 0 ? y : (a.$2 ?? 9).compareTo(b.$2 ?? 9);
      });
    return slots;
  }

  String _slotLabel((int?, int?) slot) => slot.$2 == null
      ? planYearLabel(slot.$1)
      : '${planYearLabel(slot.$1)} · ${planTermLabel(slot.$2!)}';

  bool _visible(PlanCourse c) {
    // المادة اللي اتختار لها تقدير أو اترفضت بتفضل ظاهرة حتى لو التصفية اتغيرت
    if (_grades.containsKey(c.courseId) || _failed.containsKey(c.courseId)) return true;
    if (_onlyRemaining && c.status == PlanStatus.passed) return false;
    if (_slot != null && (c.planYear, c.planTerm) != _slot) return false;
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        c.code.toLowerCase().replaceAll(' ', '').contains(q.replaceAll(' ', '')) ||
        c.title.toLowerCase().contains(q);
  }

  Future<void> _save(SemesterOption semester) async {
    if (_grades.isEmpty || _busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final saved = context.l10n.semGradesSaved(_grades.length);
    final failedText = context.l10n.semGradesFailed;
    try {
      final result = await ref
          .read(gradeActionsProvider)
          .setSemesterGrades(widget.studentId, semester.id, Map.of(_grades));
      if (!mounted) return;
      if (result.ok) {
        messenger.showSnackBar(SnackBar(content: Text(saved)));
        navigator.pop(true);
        return;
      }
      setState(() => _failed = result.failed);
      messenger.showSnackBar(SnackBar(
        content: Text(result.failed.isEmpty ? rejectionMessage(result.result) : failedText),
      ));
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(rejectionMessage(null))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semesters = ref.watch(semestersProvider).value ?? const <SemesterOption>[];
    final letters = ref.watch(allGradesProvider).value ?? const <String>[];
    // الافتراضي آخر فصل خلص (زي رصد مادة واحدة)
    final semester = semesters.where((s) => s.id == _semesterId).firstOrNull ??
        semesters.where((s) => !s.isCurrent).firstOrNull ??
        semesters.firstOrNull;
    final visible = [for (final c in widget.courses) if (_visible(c)) c]
      ..sort((a, b) {
        final y = (a.planYear ?? 99).compareTo(b.planYear ?? 99);
        if (y != 0) return y;
        final t = (a.planTerm ?? 9).compareTo(b.planTerm ?? 9);
        return t != 0 ? t : a.code.compareTo(b.code);
      });
    final slots = _slots;

    final filters = Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 260,
          child: DropdownButtonFormField<int>(
            key: const Key('sem-grades-semester'),
            initialValue: semester?.id,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.semester, isDense: true),
            onChanged: (id) => setState(() {
              _semesterId = id;
              _failed = {};
            }),
            items: [
              for (final s in semesters) DropdownMenuItem(value: s.id, child: Text(s.label)),
            ],
          ),
        ),
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<(int?, int?)?>(
            key: const Key('sem-grades-slot'),
            initialValue: _slot,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.semGradesPlace, isDense: true),
            onChanged: (s) => setState(() => _slot = s),
            items: [
              DropdownMenuItem(value: null, child: Text(context.l10n.semGradesAllPlan)),
              for (final s in slots) DropdownMenuItem(value: s, child: Text(_slotLabel(s))),
            ],
          ),
        ),
        SizedBox(
          width: 220,
          child: TextField(
            key: const Key('sem-grades-search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: context.l10n.semGradesSearch,
              isDense: true,
            ),
            onChanged: (q) => setState(() => _query = q),
          ),
        ),
        FilterChip(
          key: const Key('sem-grades-remaining'),
          label: Text(context.l10n.semGradesOnlyRemaining),
          selected: _onlyRemaining,
          onSelected: (v) => setState(() => _onlyRemaining = v),
        ),
      ],
    );

    final list = visible.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(context.l10n.semGradesNone,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ),
          )
        : ListView.separated(
            itemCount: visible.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => _CourseRow(
              course: visible[i],
              semesterId: semester?.id,
              letters: letters,
              grade: _grades[visible[i].courseId],
              error: _failed[visible[i].courseId],
              onChanged: (g) => setState(() {
                final id = visible[i].courseId;
                g == null ? _grades.remove(id) : _grades[id] = g;
                _failed.remove(id);
              }),
            ),
          );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.semGradesHelp,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        filters,
        const SizedBox(height: 8),
        Expanded(child: list),
      ],
    );

    final actions = Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.semGradesCount(_grades.length),
            key: const Key('sem-grades-count'),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          key: const Key('sem-grades-save'),
          onPressed: _busy || semester == null || _grades.isEmpty ? null : () => _save(semester),
          icon: _busy
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.save_outlined),
          label: Text(context.l10n.save),
        ),
      ],
    );

    if (context.isMobile) {
      return Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(title: Text(context.l10n.semGradesTitle)),
          body: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: body),
          bottomNavigationBar: SafeArea(
            child: Padding(padding: const EdgeInsets.all(12), child: actions),
          ),
        ),
      );
    }
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.semGradesTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Expanded(child: body),
              const SizedBox(height: 12),
              actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// صف مادة: الكود والاسم والساعات ومكانها في الخطة، وقدامها اختيار التقدير.
class _CourseRow extends StatelessWidget {
  const _CourseRow({
    required this.course,
    required this.semesterId,
    required this.letters,
    required this.grade,
    required this.error,
    required this.onChanged,
  });

  final PlanCourse course;
  final int? semesterId;
  final List<String> letters;
  final String? grade;
  final String? error;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final existing = course.attempts.where((a) => a.semesterId == semesterId).firstOrNull?.grade;
    final details = [
      creditsLabel(course.credits),
      planYearLabel(course.planYear),
      if (course.planTerm != null) planTermLabel(course.planTerm!),
      if (existing != null) context.l10n.semGradesExisting(existing),
    ].join(' · ');

    return Container(
      color: error != null ? theme.colorScheme.errorContainer.withValues(alpha: 0.4) : null,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CourseHeading(code: course.code, title: course.title),
                const SizedBox(height: 2),
                Text(details,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                if (error != null)
                  Text(rejectionMessage(error),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 96,
            child: DropdownButtonFormField<String?>(
              key: Key('sem-grade-${course.courseId}'),
              initialValue: grade,
              isExpanded: true,
              decoration: const InputDecoration(isDense: true),
              onChanged: onChanged,
              items: [
                DropdownMenuItem(value: null, child: Text(context.l10n.semGradesNoGrade)),
                for (final g in letters)
                  DropdownMenuItem(value: g, child: Text(g, textDirection: TextDirection.ltr)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
