import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/catalog_models.dart';
import '../../providers/catalog_providers.dart';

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
      title: const Text('المجموعات الاختيارية'),
      content: SizedBox(
        width: 460,
        height: 400,
        child: AsyncValueView<List<ElectiveGroup>>(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          loading: const SkeletonList(itemHeight: 56),
          data: (groups) {
            if (groups.isEmpty) {
              return const EmptyView(
                icon: Icons.folder_open_outlined,
                title: 'لا توجد مجموعات',
                message: 'المواد الاختيارية لازم تتحط في مجموعة',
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
                      '${g.code} · ${phaseLabel(g.phase)} · أقل ${creditsLabel(g.minCredits)}'),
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
          label: const Text('مجموعة جديدة'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('تم'),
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
      title: _editing ? 'تعديل مجموعة' : 'مجموعة اختيارية جديدة',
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
      deleteTitle: 'حذف مجموعة',
      deleteMessage: 'سيتم حذف المجموعة ${widget.group?.name}. '
          'لا يمكن حذف مجموعة فيها مواد.',
      children: [
        TextFormField(
          key: const Key('group-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الكود', helperText: 'مثال: BASIC_EL'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('group-name'),
          controller: _name,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'الاسم'),
          validator: (v) => v == null || v.trim().isEmpty ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _phase,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'المرحلة'),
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
          label: 'أقل عدد ساعات مطلوب من المجموعة',
          submitOnEnter: true,
        ),
      ],
    );
  }
}
