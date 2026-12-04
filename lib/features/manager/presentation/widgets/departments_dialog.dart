import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/brand.dart';
import '../../../../core/widgets/async_views.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../data/manager_models.dart';
import '../../providers/catalog_providers.dart';

/// الأقسام (التخصص الرئيسي): القائمة بعدد برامج كل قسم، وإضافة وتعديل وحذف.
/// قسم البرنامج نفسه بيتحدد من فورم البرنامج.
Future<void> showDepartmentsDialog(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const DepartmentsDialog(),
);

class DepartmentsDialog extends ConsumerWidget {
  const DepartmentsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final programs = ref.watch(programsProvider).value ?? const <ProgramOption>[];

    return AlertDialog(
      title: Text(l10n.departmentsTitle),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.departmentsHelp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: AsyncValueView<List<Department>>(
                value: ref.watch(departmentsProvider),
                onRetry: () => ref.invalidate(departmentsProvider),
                loading: const SizedBox(
                  height: 80,
                  child: Center(child: CircularProgressIndicator()),
                ),
                data: (departments) => departments.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(l10n.noDepartments),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final d in departments)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Material(
                                shape: Brand.shape(
                                  side: BorderSide(color: context.brand.hairline),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  key: Key('department-${d.code}'),
                                  title: Text(d.displayName),
                                  subtitle: Text(
                                    '${d.code} · ${l10n.departmentProgramsCount(programs.where((p) => p.departmentId == d.id).length)}',
                                  ),
                                  trailing: const Icon(Icons.edit_outlined, size: 18),
                                  onTap: () =>
                                      showDepartmentFormDialog(context, department: d),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          key: const Key('new-department'),
          onPressed: () => showDepartmentFormDialog(context),
          icon: const Icon(Icons.add),
          label: Text(l10n.newDepartment),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

/// إضافة قسم ([department] = null) أو تعديله أو حذفه. بيرجّع true لو اتحفظ أو اتحذف.
Future<bool> showDepartmentFormDialog(
  BuildContext context, {
  Department? department,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => DepartmentFormDialog(department: department),
    ) ??
    false;

class DepartmentFormDialog extends ConsumerStatefulWidget {
  const DepartmentFormDialog({super.key, this.department});

  final Department? department;

  @override
  ConsumerState<DepartmentFormDialog> createState() =>
      _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends ConsumerState<DepartmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.department?.code);
  late final _nameAr = TextEditingController(text: widget.department?.nameAr);
  late final _nameEn = TextEditingController(text: widget.department?.nameEn);

  @override
  void dispose() {
    for (final c in [_code, _nameAr, _nameEn]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final result = await ref
        .read(catalogActionsProvider)
        .saveDepartment(
          id: widget.department?.id,
          code: _code.text,
          nameAr: _nameAr.text,
          nameEn: _nameEn.text,
        );
    return result.result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.department != null;
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l10n.required : null;

    return FormDialogFrame(
      title: editing ? l10n.editDepartment : l10n.newDepartment,
      formKey: _formKey,
      onSubmit: _save,
      onDelete: editing
          ? () => ref
                .read(catalogActionsProvider)
                .deleteDepartment(widget.department!.id)
          : null,
      deleteTitle: l10n.deleteDepartment,
      deleteMessage: l10n.deleteDepartmentMessage(
        widget.department?.displayName ?? '',
      ),
      children: [
        TextFormField(
          key: const Key('department-code'),
          controller: _code,
          autofocus: true,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.departmentCode,
            helperText: l10n.departmentCodeHelp,
          ),
          validator: required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('department-name-ar'),
          controller: _nameAr,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.departmentNameAr),
          validator: required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('department-name-en'),
          controller: _nameEn,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l10n.departmentNameEn),
          validator: required,
          onFieldSubmitted: (_) =>
              FormDialogFrameState.maybeOf(context)?.submit(),
        ),
      ],
    );
  }
}
