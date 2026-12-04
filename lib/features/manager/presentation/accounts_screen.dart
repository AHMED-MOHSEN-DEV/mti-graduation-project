import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/widgets/async_views.dart';
import '../../../core/widgets/status_badge.dart';
import '../../auth/data/user_role.dart';
import '../data/manager_models.dart';
import '../providers/catalog_providers.dart';
import '../providers/manager_providers.dart';
import 'widgets/advisor_loads_dialog.dart';
import 'widgets/credentials_dialog.dart';
import 'widgets/delete_user_dialog.dart';
import 'widgets/import_dialog.dart';
import 'widgets/user_form_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// الحسابات: إضافة وتعديل الطلاب والموظفين، واستيراد جماعي من ملف.
class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<ManagedUser>>(
      value: ref.watch(managedUsersProvider),
      onRetry: () => ref.invalidate(managedUsersProvider),
      loading: const SkeletonList(itemHeight: 64),
      data: (users) => _Body(users),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(this.users);

  final List<ManagedUser> users;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(accountSearchProvider);
    final filter = ref.watch(accountFilterProvider);
    final programCodes = {
      for (final p in ref.watch(programsProvider).value ?? const <ProgramOption>[])
        p.id: p.code,
    };
    final shown = [
      for (final u in users)
        if (filter.accepts(u) && u.matches(query)) u,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  onChanged: ref.read(accountSearchProvider.notifier).set,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: context.l10n.searchByUniversityCodeOr,
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              FilledButton.icon(
                style: AppTheme.primaryAction(context),
                onPressed: () => _addAccount(context, ref),
                icon: const Icon(Icons.person_add_alt),
                label: Text(context.l10n.addAnAccount),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => showImportDialog(context, usersImportJob),
                icon: const Icon(Icons.upload_file),
                label: Text(context.l10n.importFromAFile),
              ),
              OutlinedButton.icon(
                key: const Key('advising-load'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => showAdvisorLoadsDialog(context),
                icon: const Icon(Icons.supervisor_account_outlined),
                label: Text(context.l10n.advisingLoad),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final f in AccountFilter.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(
                    label: Text('${f.label} (${users.where(f.accepts).length})'),
                    selected: f == filter,
                    onSelected: (_) =>
                        ref.read(accountFilterProvider.notifier).set(f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(accountActionsProvider).refresh(),
            child: shown.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: constraints.maxHeight,
                        child: EmptyView(
                          icon: users.isEmpty
                              ? Icons.group_add_outlined
                              : Icons.search_off,
                          title: users.isEmpty ? context.l10n.noAccounts : context.l10n.noResults,
                          message: users.isEmpty
                              ? context.l10n.addAnAccountOrImport
                              : context.l10n.tryADifferentSearchOr,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    key: const Key('accounts-list'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) => _UserTile(
                      shown[i],
                      programCodes: programCodes,
                      onTap: () => _edit(context, ref, shown[i]),
                      onDelete: () => _delete(context, shown[i]),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _addAccount(BuildContext context, WidgetRef ref) async {
    final result = await showUserFormDialog(context);
    if (result is AccountResult && result.ok && context.mounted) {
      final created = ref
          .read(managedUsersProvider)
          .value
          ?.where((u) => u.id == result.id)
          .firstOrNull;
      await showCredentialsDialog(
        context,
        title: context.l10n.accountCreated,
        code: created?.universityCode ?? '',
        name: created?.fullName,
        password: result.password!,
      );
    }
  }

  Future<void> _delete(BuildContext context, ManagedUser user) async {
    final deleted = await showDeleteUserDialog(context, user);
    if (deleted && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.accountDeleted(user.fullName))));
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, ManagedUser user) async {
    final saved = await showUserFormDialog(context, user: user);
    if (saved == UserFormDialog.deleted && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.accountDeleted(user.fullName))));
      return;
    }
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(context.l10n.sDetailsWereSaved(user.fullName)),
          backgroundColor: UiStatus.available.color(context),
        ));
    }
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile(
    this.user, {
    required this.onTap,
    required this.onDelete,
    this.programCodes = const {},
  });

  final ManagedUser user;
  final Map<int, String> programCodes;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final status = user.status;

    return ListTile(
      onTap: onTap,
      leading: Icon(user.isStudent ? Icons.person_outline : Icons.badge_outlined),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            user.universityCode,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: AppTheme.monoFontFamily,
              fontSize: 12,
              color: muted,
            ),
          ),
          Text(user.fullName),
        ],
      ),
      subtitle: Text([
        user.role.labelAr,
        if (user.programCode != null)
          user.regulationCode == null
              ? user.programCode!
              : '${user.programCode} (${user.regulationCode})',
        if (user.role == UserRole.coordinator || user.role == UserRole.assistant)
          user.staffProgramIds.isEmpty
              ? context.l10n.allPrograms
              : user.staffProgramIds.map((id) => programCodes[id] ?? '$id').join(' + '),
        if (user.advisorName != null) context.l10n.advisor(user.advisorName!),
        if (user.phone != null) user.phone!,
      ].join(' · ')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (user.isStudent && status != null && status != 'active')
            StatusBadge(UiStatus.warning,
                label: studentStatuses[status] ?? status, showIcon: false),
          // تعديل أو حذف من القائمة على طول (الحذف كمان في فورم الحساب)
          PopupMenuButton<VoidCallback>(
            key: Key('user-menu-${user.universityCode}'),
            tooltip: context.l10n.accountActions,
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: onTap,
                child: ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(context.l10n.editAccount),
                ),
              ),
              PopupMenuItem(
                key: const Key('menu-delete-user'),
                value: onDelete,
                child: ListTile(
                  leading: Icon(Icons.delete_outline,
                      color: UiStatus.rejected.color(context)),
                  title: Text(
                    context.l10n.deleteAccount,
                    style: TextStyle(color: UiStatus.rejected.color(context)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
