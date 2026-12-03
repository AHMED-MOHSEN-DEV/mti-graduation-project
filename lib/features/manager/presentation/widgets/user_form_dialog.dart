import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/rejection_messages.dart';
import '../../../../core/theme/status_style.dart';
import '../../../auth/data/user_role.dart';
import '../../data/catalog_models.dart';
import '../../data/import_file.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/manager_providers.dart';
import '../../../registration/presentation/widgets/action_feedback.dart';
import 'credentials_dialog.dart';
import 'delete_user_dialog.dart';
import '../../../../core/l10n/l10n.dart';

/// إضافة حساب جديد ([user] = null) أو تعديل حساب موجود.
/// بيرجّع [AccountResult] لو اتضاف حساب (عشان الشاشة تعرض كلمة السر)، أو true لو اتعدّل،
/// أو [UserFormDialog.deleted] لو اتحذف.
Future<Object?> showUserFormDialog(BuildContext context, {ManagedUser? user}) =>
    showDialog<Object>(
      context: context,
      builder: (context) => UserFormDialog(user: user),
    );

class UserFormDialog extends ConsumerStatefulWidget {
  const UserFormDialog({super.key, this.user});

  final ManagedUser? user;

  /// اللي الحوار بيرجّعه لو الحساب اتحذف من جواه.
  static const deleted = 'deleted';

  @override
  ConsumerState<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.user?.universityCode);
  late final _name = TextEditingController(text: widget.user?.fullName);
  late final _phone = TextEditingController(text: widget.user?.phone);
  final _password = TextEditingController();

  late UserRole _role = widget.user?.role ?? UserRole.student;
  late int? _programId = widget.user?.programId;
  late String? _advisorId = widget.user?.advisorId;
  late String _status = widget.user?.status ?? 'active';
  late final Set<int> _coordPrograms = {...?widget.user?.staffProgramIds};
  bool _busy = false;
  String? _error;

  bool get _editing => widget.user != null;
  bool get _isStudent => _role == UserRole.student;
  // المنسق والمعيد ليهم برامج (فاضية = كل البرامج)
  bool get _isCoordinator =>
      _role == UserRole.coordinator || _role == UserRole.assistant;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  List<int> get _sortedPrograms => _coordPrograms.toList()..sort();

  bool get _programsChanged =>
      !(widget.user!.staffProgramIds.toSet().difference(_coordPrograms).isEmpty &&
          _coordPrograms.difference(widget.user!.staffProgramIds.toSet()).isEmpty);

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final programs = ref.read(programsProvider).value ?? const <ProgramOption>[];
    final programId = _programId ?? (programs.length == 1 ? programs.first.id : null);
    final actions = ref.read(accountActionsProvider);

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_editing) {
        final user = widget.user!;
        final code = await actions.update(
          user.id,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          programId: user.isStudent && programId != user.programId ? programId : null,
          advisorId: user.isStudent ? _advisorId : null,
          clearAdvisor: user.isStudent && _advisorId == null && user.advisorId != null,
          status: user.isStudent && _status != user.status ? _status : null,
        );
        if (code == 'ok' && _isCoordinator && _programsChanged) {
          final assigned = await actions.setStaffPrograms(user.id, _sortedPrograms);
          if (assigned != 'ok') {
            setState(() => _error = rejectionMessage(assigned));
            _busy = false;
            return;
          }
        }
        if (code == 'ok') {
          navigator.pop(true);
          return;
        }
        setState(() => _error = rejectionMessage(code));
      } else {
        final result = await actions.create(
          code: _code.text.trim(),
          name: _name.text.trim(),
          role: _role,
          programId: _isStudent ? programId : null,
          advisorId: _isStudent ? _advisorId : null,
          phone: _phone.text.trim(),
          password: _password.text,
        );
        if (result.ok) {
          if (_isCoordinator && _coordPrograms.isNotEmpty && result.id != null) {
            try {
              await actions.setStaffPrograms(result.id!, _sortedPrograms);
            } catch (_) {
              // الحساب اتعمل؛ المسئول يقدر يعدّل البرامج من قايمة الحسابات
            }
          }
          navigator.pop(result);
          return;
        }
        setState(() => _error = rejectionMessage(result.result));
      }
    } catch (_) {
      setState(() => _error = context.l10n.couldntReachTheServerPlease);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resetPassword() async {
    final user = widget.user!;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.resetPassword,
      message: context.l10n.aNewPasswordWillBe(user.fullName),
      confirmLabel: context.l10n.reset,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result =
          await ref.read(accountActionsProvider).resetPassword(user.id);
      if (!mounted) return;
      setState(() => _busy = false);
      if (result.ok) {
        await showCredentialsDialog(
          context,
          title: context.l10n.newPassword,
          code: user.universityCode,
          name: user.fullName,
          password: result.password!,
        );
      } else {
        setState(() => _error = rejectionMessage(result.result));
      }
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldntReachTheServerPlease);
    }
    if (mounted) setState(() => _busy = false);
  }

  /// كلمة السر المحفوظة، بعد تنبيه إن العرض بيتسجل.
  Future<void> _revealPassword() async {
    final user = widget.user!;
    final confirmed = await confirmAction(
      context,
      title: context.l10n.showSavedPassword,
      message: context.l10n.showSavedPasswordConfirm(user.fullName),
      confirmLabel: context.l10n.showSavedPassword,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(accountActionsProvider).revealPassword(user.id);
      if (!mounted) return;
      setState(() => _busy = false);
      if (result.ok) {
        await showCredentialsDialog(
          context,
          title: context.l10n.savedPassword,
          code: user.universityCode,
          name: user.fullName,
          password: result.password!,
          note: context.l10n.savedPasswordNote,
        );
      } else {
        setState(() => _error = rejectionMessage(result.result));
      }
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.couldntReachTheServerPlease);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _delete() async {
    final user = widget.user!;
    final deleted = await showDeleteUserDialog(context, user);
    if (deleted && mounted) Navigator.of(context).pop(UserFormDialog.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final programs = ref.watch(programsProvider).value ?? const <ProgramOption>[];
    final advisors = ref.watch(advisorsProvider);
    final regulations = ref.watch(regulationsProvider).value ?? const <Regulation>[];
    String programLabel(ProgramOption p) {
      final reg = regulations.where((r) => r.id == p.regulationId).firstOrNull;
      // كود اللائحة بيظهر بس لما يبقى فيه أكتر من لائحة
      final suffix = reg != null && regulations.length > 1
          ? ' (${reg.code}${reg.isPublished ? '' : ' · ${context.l10n.draft}'})'
          : '';
      return '${p.code} · ${p.displayName}$suffix';
    }

    // لو فيه برنامج واحد بس هو الافتراضي
    final programId = _programId ?? (programs.length == 1 ? programs.first.id : null);
    final locked = _editing && (widget.user!.recordCount > 0);

    return AlertDialog(
      title: Text(_editing ? context.l10n.editAccount : context.l10n.addAnAccount),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_editing)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${widget.user!.universityCode} · ${widget.user!.role.labelAr}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  )
                else ...[
                  TextFormField(
                    key: const Key('user-code'),
                    controller: _code,
                    autofocus: true,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                        labelText: context.l10n.universityCode,
                        helperText: context.l10n.itsTheSignInName),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? context.l10n.theCodeIsRequired : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const Key('user-name'),
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: context.l10n.name),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? context.l10n.nameIsRequired : null,
                ),
                const SizedBox(height: 12),
                if (!_editing) ...[
                  DropdownButtonFormField<UserRole>(
                    key: const Key('user-role'),
                    initialValue: _role,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.l10n.role),
                    onChanged: (r) => setState(() => _role = r ?? _role),
                    items: [
                      for (final r in [UserRole.student, ...staffRoles])
                        DropdownMenuItem(value: r, child: Text(r.labelAr)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (_isStudent) ...[
                  DropdownButtonFormField<int>(
                    key: const Key('user-program'),
                    initialValue: programId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.l10n.studyProgram,
                      helperText: locked
                          ? context.l10n.cantBeChangedTheStudent
                          : null,
                    ),
                    onChanged:
                        locked ? null : (id) => setState(() => _programId = id),
                    validator: (v) => v == null ? context.l10n.chooseTheProgram : null,
                    items: [
                      for (final p in programs)
                        DropdownMenuItem(value: p.id, child: Text(programLabel(p))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    key: const Key('user-advisor'),
                    initialValue: advisors.any((a) => a.id == _advisorId) ? _advisorId : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.l10n.academicAdvisor),
                    onChanged: (id) => setState(() => _advisorId = id),
                    items: [
                      DropdownMenuItem(value: null, child: Text(context.l10n.noAdvisor)),
                      for (final a in advisors)
                        DropdownMenuItem(
                            value: a.id,
                            child: Text('${a.universityCode} · ${a.fullName}')),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (_isCoordinator) ...[
                  Text(context.l10n.programsTheyCoordinate, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.ifNoneIsChosenThey,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final p in programs)
                        FilterChip(
                          key: Key('coord-program-${p.id}'),
                          label: Text(programLabel(p)),
                          selected: _coordPrograms.contains(p.id),
                          onSelected: (on) => setState(() =>
                              on ? _coordPrograms.add(p.id) : _coordPrograms.remove(p.id)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (_editing && _isStudent) ...[
                  DropdownButtonFormField<String>(
                    key: const Key('user-status'),
                    initialValue: _status,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.l10n.studyStatus),
                    onChanged: (s) => setState(() => _status = s ?? _status),
                    items: [
                      for (final e in studentStatuses.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const Key('user-phone'),
                  controller: _phone,
                  textDirection: TextDirection.ltr,
                  textInputAction:
                      _editing ? TextInputAction.done : TextInputAction.next,
                  onFieldSubmitted: _editing ? (_) => _submit() : null,
                  decoration: InputDecoration(labelText: context.l10n.phoneNumberOptional),
                ),
                if (!_editing) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('user-password'),
                    controller: _password,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: context.l10n.passwordOptional,
                      helperText: context.l10n.ifLeftEmptyARandom,
                    ),
                  ),
                ],
                if (_editing) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: _busy ? null : _resetPassword,
                        icon: const Icon(Icons.lock_reset),
                        label: Text(context.l10n.resetPassword),
                      ),
                      TextButton.icon(
                        key: const Key('reveal-password'),
                        onPressed: _busy ? null : _revealPassword,
                        icon: const Icon(Icons.visibility_outlined),
                        label: Text(context.l10n.showSavedPassword),
                      ),
                      TextButton.icon(
                        key: const Key('delete-user'),
                        style: TextButton.styleFrom(
                          foregroundColor: UiStatus.rejected.color(context),
                        ),
                        onPressed: _busy ? null : _delete,
                        icon: const Icon(Icons.delete_outline),
                        label: Text(context.l10n.deleteAccount),
                      ),
                    ],
                  ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      key: const Key('user-form-error'),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: UiStatus.rejected.color(context)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(_editing ? context.l10n.save : context.l10n.add),
        ),
      ],
    );
  }
}
