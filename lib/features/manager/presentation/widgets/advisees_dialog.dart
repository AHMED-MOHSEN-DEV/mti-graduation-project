import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/theme/status_style.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import '../../data/manager_models.dart';
import '../../providers/manager_providers.dart';

/// طلاب دكتور معين في الإشراف: يتشالوا، أو يتضاف لستة طلاب بعينهم (اختيار أو لصق أكواد).
Future<void> showAdviseesDialog(BuildContext context, AdvisorLoad advisor) =>
    showDialog<void>(
      context: context,
      builder: (context) => _AdviseesDialog(advisor),
    );

/// الأكواد من نص ملصوق من Excel: سطور أو فواصل أو مسافات.
List<String> parsePastedCodes(String text) => [
  ...{
    for (final c in text.split(RegExp(r'[\s,;،]+')))
      if (c.trim().isNotEmpty) c.trim(),
  },
];

class _AdviseesDialog extends ConsumerStatefulWidget {
  const _AdviseesDialog(this.advisor);

  final AdvisorLoad advisor;

  @override
  ConsumerState<_AdviseesDialog> createState() => _AdviseesDialogState();
}

class _AdviseesDialogState extends ConsumerState<_AdviseesDialog> {
  String _query = '';
  bool _busy = false;

  AdvisorLoad get _advisor => widget.advisor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final load = ref
        .watch(advisorLoadsProvider)
        .value
        ?.where((l) => l.advisorId == _advisor.advisorId)
        .firstOrNull;
    final capacity = (load ?? _advisor).capacity;
    final count = (load ?? _advisor).students;

    return AlertDialog(
      title: Text(context.l10n.adviseesOf(_advisor.fullName)),
      content: SizedBox(
        width: 600,
        height: 520,
        child: AsyncValueView<List<ManagedUser>>(
          value: ref.watch(managedUsersProvider),
          onRetry: () => ref.invalidate(managedUsersProvider),
          loading: const SkeletonList(count: 5, itemHeight: 56),
          data: (users) {
            final mine = [
              for (final u in users)
                if (u.isStudent && u.advisorId == _advisor.advisorId) u,
            ];
            final shown = [
              for (final u in mine)
                if (u.matches(_query)) u,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        capacity == null
                            ? context.l10n.advisorStudentsNoCapacity(count)
                            : context.l10n.advisorStudentsOfCapacity(
                                count,
                                capacity,
                              ),
                        key: const Key('advisees-count'),
                        style: Brand.numeric(theme.textTheme.titleSmall),
                      ),
                    ),
                    FilledButton.icon(
                      key: const Key('add-advisees'),
                      onPressed: _busy ? null : () => _add(users),
                      icon: const Icon(Icons.group_add_outlined),
                      label: Text(context.l10n.addStudents),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchByUniversityCodeOr,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: mine.isEmpty
                      ? EmptyView(
                          icon: Icons.groups_outlined,
                          title: context.l10n.noAdvisees,
                        )
                      : ListView.separated(
                          key: const Key('advisees-list'),
                          itemCount: shown.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) => _StudentTile(
                            shown[i],
                            trailing: IconButton(
                              key: Key(
                                'remove-advisee-${shown[i].universityCode}',
                              ),
                              tooltip: context.l10n.removeFromAdvising,
                              icon: const Icon(Icons.person_remove_outlined),
                              onPressed: _busy ? null : () => _remove(shown[i]),
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.close),
        ),
      ],
    );
  }

  Future<void> _remove(ManagedUser student) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l10n.removeAdviseeTitle(student.fullName),
      message: l10n.removeAdviseeMessage,
      confirmLabel: l10n.remove,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    await runRegistrationAction(
      context,
      action: () async {
        final r = await ref.read(accountActionsProvider).assignAdvisees(null, [
          student.universityCode,
        ], dryRun: false);
        return r.result;
      },
      successMessage: l10n.adviseeRemoved(student.universityCode),
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _add(List<ManagedUser> users) async {
    final codes = await showDialog<List<String>>(
      context: context,
      builder: (context) => _PickStudentsDialog(
        advisor: _advisor,
        students: [
          for (final u in users)
            if (u.isStudent && u.advisorId != _advisor.advisorId) u,
        ],
      ),
    );
    if (codes == null || codes.isEmpty || !mounted) return;

    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(accountActionsProvider);
    void show(String text, {bool ok = false}) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: ok
              ? UiStatus.available.color(context)
              : Theme.of(context).colorScheme.error,
        ),
      );

    setState(() => _busy = true);
    try {
      final preview = await actions.assignAdvisees(
        _advisor.advisorId,
        codes,
        dryRun: true,
      );
      if (!mounted) return;
      if (!preview.ok) {
        show(_problem(preview));
        return;
      }
      if (preview.assigned == 0) {
        show(l10n.assignNothingNew);
        return;
      }
      final confirmed = await confirmAction(
        context,
        title: l10n.adviseesOf(_advisor.fullName),
        message: [
          l10n.assignPreview(preview.assigned, preview.moved, preview.already),
          if (preview.capacity != null && preview.load != null)
            l10n.assignLoadAfter(preview.load!, preview.capacity!),
        ].join('\n'),
        confirmLabel: l10n.assignAction,
      );
      if (!confirmed || !mounted) return;
      final done = await actions.assignAdvisees(
        _advisor.advisorId,
        codes,
        dryRun: false,
      );
      if (!mounted) return;
      done.ok
          ? show(l10n.assignDone(done.assigned), ok: true)
          : show(_problem(done));
    } catch (_) {
      show(l10n.couldntReachTheServerPlease);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _problem(AssignReport r) {
    final l10n = context.l10n;
    return switch (r.result) {
      'unknown_codes' => [
        if (r.unknown.isNotEmpty) l10n.assignUnknownCodes(r.unknown.join('، ')),
        if (r.notStudents.isNotEmpty)
          l10n.assignNotStudents(r.notStudents.join('، ')),
      ].join('\n'),
      'advisor_full' => l10n.assignAdvisorFull(r.load ?? 0, r.capacity ?? 0),
      _ => rejectionMessage(r.result),
    };
  }
}

/// اختيار طلاب من القائمة (بحث، واللي من غير مرشد الأول)، أو لصق عمود أكواد من Excel.
class _PickStudentsDialog extends StatefulWidget {
  const _PickStudentsDialog({required this.advisor, required this.students});

  final AdvisorLoad advisor;
  final List<ManagedUser> students;

  @override
  State<_PickStudentsDialog> createState() => _PickStudentsDialogState();
}

class _PickStudentsDialogState extends State<_PickStudentsDialog> {
  final _selected = <String>{};
  final _paste = TextEditingController();
  String _query = '';
  bool _onlyFree = true;
  bool _pasting = false;

  @override
  void dispose() {
    _paste.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final s in widget.students)
        if ((!_onlyFree || s.advisorId == null) && s.matches(_query)) s,
    ];

    return AlertDialog(
      title: Text(context.l10n.pickStudents(widget.advisor.fullName)),
      content: SizedBox(
        width: 600,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 260,
                  child: TextField(
                    key: const Key('pick-search'),
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: context.l10n.searchByUniversityCodeOr,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
                FilterChip(
                  key: const Key('only-free'),
                  label: Text(context.l10n.onlyWithoutAdvisor),
                  selected: _onlyFree,
                  onSelected: (v) => setState(() => _onlyFree = v),
                ),
                TextButton.icon(
                  key: const Key('paste-codes'),
                  onPressed: () => setState(() => _pasting = !_pasting),
                  icon: const Icon(Icons.content_paste),
                  label: Text(context.l10n.pasteCodes),
                ),
              ],
            ),
            if (_pasting) ...[
              const SizedBox(height: 8),
              TextField(
                key: const Key('pasted-codes'),
                controller: _paste,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: context.l10n.pasteCodesHint,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const Key('select-pasted'),
                  onPressed: _selectPasted,
                  child: Text(context.l10n.selectPastedCodes),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                key: const Key('pick-list'),
                itemCount: shown.length,
                itemBuilder: (context, i) {
                  final s = shown[i];
                  return CheckboxListTile(
                    key: Key('pick-${s.universityCode}'),
                    value: _selected.contains(s.universityCode),
                    onChanged: (v) => setState(
                      () => v == true
                          ? _selected.add(s.universityCode)
                          : _selected.remove(s.universityCode),
                    ),
                    title: Text(s.fullName),
                    subtitle: Text(
                      [
                        s.universityCode,
                        ?s.programCode,
                        s.advisorName ?? context.l10n.withoutAdvisor,
                      ].join(' · '),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirm-pick'),
          onPressed: _selected.isEmpty
              ? null
              : () => Navigator.of(context).pop(_selected.toList()),
          child: Text(context.l10n.addSelectedCount(_selected.length)),
        ),
      ],
    );
  }

  void _selectPasted() {
    final codes = parsePastedCodes(_paste.text);
    if (codes.isEmpty) return;
    // الكود اللي مش في القائمة بيتبعت برضه، والداتابيز بترد إنه مش موجود
    setState(() {
      _selected.addAll(codes);
      _pasting = false;
      _paste.clear();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.pastedCodesSelected(codes.length))),
      );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile(this.student, {this.trailing});

  final ManagedUser student;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(student.fullName),
    subtitle: Text(
      [
        student.universityCode,
        ?student.programCode,
        if (student.status != null) studentStatuses[student.status] ?? '',
      ].join(' · '),
      style: Brand.code(context),
    ),
    trailing: trailing,
  );
}
