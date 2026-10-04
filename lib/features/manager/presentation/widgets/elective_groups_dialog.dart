import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';
import '../../../../core/l10n/l10n.dart';

/// المجموعات الاختيارية لبرنامج: عرض وإضافة وتعديل وحذف.
Future<void> showElectiveGroupsDialog(BuildContext context,
        {required int programId}) =>
    showDialog<void>(
      context: context,
      builder: (context) => ElectiveGroupsDialog(programId: programId),
    );

class ElectiveGroupsDialog extends ConsumerWidget {
  const ElectiveGroupsDialog({super.key, required this.programId});

  final int programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = programGroupsProvider(programId);

    return AlertDialog(
      title: Text(context.l10n.electiveGroups),
      content: SizedBox(
        width: 460,
        height: 400,
        child: AsyncValueView<List<ElectiveGroup>>(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          loading: const SkeletonList(itemHeight: 56),
          data: (groups) {
            if (groups.isEmpty) {
              return EmptyView(
                icon: Icons.folder_open_outlined,
                title: context.l10n.noGroups,
                message: context.l10n.electiveCoursesMustBePlaced,
              );
            }
            return ListView.separated(
              itemCount: groups.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final g = groups[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(g.name),
                  subtitle: Text(
                      context.l10n.atLeast(g.code, phaseLabel(g.phase), creditsLabel(g.minCredits))),
                  trailing: const Icon(Icons.edit_outlined, size: 18),
                  onTap: () => showDialog<bool>(
                    context: context,
                    builder: (context) =>
                        _GroupFormDialog(programId: programId, group: g),
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => showDialog<bool>(
            context: context,
            builder: (context) => _GroupFormDialog(programId: programId),
          ),
          icon: const Icon(Icons.add),
          label: Text(context.l10n.newGroup),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.done),
        ),
      ],
    );
  }
}

class _GroupFormDialog extends ConsumerStatefulWidget {
  const _GroupFormDialog({required this.programId, this.group});

  final int programId;
  final ElectiveGroup? group;

  @override
  ConsumerState<_GroupFormDialog> createState() => _GroupFormDialogState();
}

class _GroupFormDialogState extends ConsumerState<_GroupFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.group?.code);
  late final _name = TextEditingController(text: widget.group?.name);
  late final _min =
      TextEditingController(text: widget.group?.minCredits.toString());
  late String _phase = widget.group?.phase ?? 'basic';

  bool get _editing => widget.group != null;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _min.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialogFrame(
      title: _editing ? context.l10n.editGroup : context.l10n.newElectiveGroup,
      formKey: _formKey,
      onSubmit: () async => (await ref.read(catalogActionsProvider).saveGroup(
                id: widget.group?.id,
                programId: widget.programId,
                code: _code.text,
                name: _name.text,
                phase: _phase,
                minCredits: IntField.parse(_min)!,
              ))
          .result,
      onDelete: _editing
          ? () => ref.read(catalogActionsProvider).deleteGroup(widget.group!.id)
          : null,
      deleteTitle: context.l10n.deleteGroup,
      deleteMessage: context.l10n.theGroupWillBeDeleted(widget.group?.name ?? ''),
      children: [
        TextFormField(
          key: const Key('group-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.code, helperText: context.l10n.exampleBasicEl),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('group-name'),
          controller: _name,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: context.l10n.name),
          validator: (v) => v == null || v.trim().isEmpty ? context.l10n.required : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _phase,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.phase),
          onChanged: (p) => setState(() => _phase = p ?? _phase),
          items: [
            for (final p in const ['preparatory', 'basic', 'specialized'])
              DropdownMenuItem(value: p, child: Text(phaseLabel(p))),
          ],
        ),
        const SizedBox(height: 12),
        IntField(
          key: const Key('group-min'),
          controller: _min,
          label: context.l10n.minimumCreditsRequiredFromThe,
          submitOnEnter: true,
        ),
      ],
    );
  }
}
