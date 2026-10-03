import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/list_detail_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/async_views.dart';
import '../../registration/presentation/widgets/action_feedback.dart';
import '../data/catalog_models.dart';
import '../data/manager_models.dart';
import '../providers/catalog_providers.dart';
import 'widgets/new_regulation_wizard.dart';
import 'widgets/program_dialogs.dart';
import 'widgets/program_plan_view.dart';
import 'widgets/regulation_form_dialog.dart';

/// اللوائح: كل لائحة وبرامجها، والضغط على برنامج بيفتح خطته للتعديل.
class RegulationsScreen extends ConsumerWidget {
  const RegulationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final programs = ref.watch(programsProvider);

    return AsyncValueView<List<Regulation>>(
      value: ref.watch(regulationsProvider),
      onRetry: () {
        ref.invalidate(regulationsProvider);
        ref.invalidate(programsProvider);
      },
      loading: const SkeletonList(itemHeight: 96),
      data: (regulations) => ListDetailLayout(
        listWidth: 380,
        list: _RegulationsPane(
          regulations: regulations,
          programs: programs.value ?? const [],
        ),
        detail: const _DetailPane(),
      ),
    );
  }
}

class _RegulationsPane extends ConsumerWidget {
  const _RegulationsPane({required this.regulations, required this.programs});

  final List<Regulation> regulations;
  final List<ProgramOption> programs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      key: const Key('regulations-list'),
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              key: const Key('new-regulation-wizard'),
              style: AppTheme.primaryAction(context),
              onPressed: () async {
                final created = await showNewRegulationWizard(context);
                if (created && context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(const SnackBar(
                      content: Text('تم إنشاء اللائحة كمسودة. انشرها لتظهر لطلابها.'),
                    ));
                }
              },
              icon: const Icon(Icons.auto_awesome_motion_outlined),
              label: const Text('لائحة جديدة بخطتها'),
            ),
            OutlinedButton.icon(
              key: const Key('new-regulation-empty'),
              onPressed: () => showRegulationFormDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('لائحة فاضية'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (regulations.isEmpty)
          const SizedBox(
            height: 320,
            child: EmptyView(
              icon: Icons.gavel_outlined,
              title: 'لا توجد لوائح',
              message: 'أنشئ لائحة ثم أضف لها برامجها',
            ),
          ),
        for (final r in regulations)
          _RegulationCard(
            regulation: r,
            programs: [
              for (final p in programs)
                if (p.regulationId == r.id) p,
            ],
          ),
      ],
    );
  }
}

class _RegulationCard extends ConsumerWidget {
  const _RegulationCard({required this.regulation, required this.programs});

  final Regulation regulation;
  final List<ProgramOption> programs;

  Future<void> _togglePublished(BuildContext context, WidgetRef ref) async {
    final publish = !regulation.isPublished;
    final confirmed = await confirmAction(
      context,
      title: publish ? 'نشر اللائحة' : 'إخفاء اللائحة',
      message: publish
          ? 'طلاب برامج ${regulation.nameAr} هيشوفوا خطتهم والمواد المتاحة ويقدروا يسجلوا.'
          : 'طلاب برامج ${regulation.nameAr} مش هيشوفوا خطتهم ولا مواد متاحة، ولا يقدروا يسجلوا '
              'لحد ما تنشرها تاني. تسجيلاتهم الحالية مش بتتأثر.',
      confirmLabel: publish ? 'نشر' : 'إخفاء',
      destructive: !publish,
    );
    if (!confirmed || !context.mounted) return;
    await runRegistrationAction(
      context,
      action: () => ref
          .read(catalogActionsProvider)
          .setRegulationPublished(regulation.id, publish),
      successMessage: publish ? 'تم نشر اللائحة للطلاب' : 'تم إخفاء اللائحة عن الطلاب',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final sideBySide = ListDetailLayout.showsDetail(context);
    final selectedId = sideBySide ? ref.watch(selectedProgramIdProvider) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(regulation.nameAr, style: theme.textTheme.titleMedium),
              subtitle: Text(
                [
                  regulation.code,
                  if (regulation.effectiveYear != null) '${regulation.effectiveYear}',
                  regulation.limitsLabel,
                ].join(' · '),
              ),
              trailing: IconButton(
                tooltip: 'تعديل اللائحة',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    showRegulationFormDialog(context, regulation: regulation),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _PublishChip(published: regulation.isPublished),
                  TextButton.icon(
                    key: Key('publish-${regulation.id}'),
                    onPressed: () => _togglePublished(context, ref),
                    icon: Icon(regulation.isPublished
                        ? Icons.visibility_off_outlined
                        : Icons.publish_outlined),
                    label: Text(regulation.isPublished
                        ? 'إخفاء عن الطلاب'
                        : 'نشر للطلاب'),
                  ),
                ],
              ),
            ),
            for (final p in programs)
              ListTile(
                key: Key('program-${p.id}'),
                selected: p.id == selectedId,
                selectedTileColor: theme.colorScheme.secondaryContainer,
                leading: const Icon(Icons.school_outlined),
                title: Text(p.nameAr),
                subtitle: Text('${p.code} · ${creditsLabel(p.totalCredits)}'),
                onTap: () => sideBySide
                    ? ref.read(selectedProgramIdProvider.notifier).set(p.id)
                    : context.push('/admin/manage/regulations/programs/${p.id}'),
              ),
            if (programs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text('لا توجد برامج في هذه اللائحة',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextButton.icon(
                  onPressed: () => showProgramFormDialog(
                    context,
                    regulationId: regulation.id,
                    onSaved: (id) =>
                        ref.read(selectedProgramIdProvider.notifier).set(id),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('برنامج جديد'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// حالة النشر: منشورة (أخضر) أو مسودة (كهرماني، مش ظاهرة للطلاب).
class _PublishChip extends StatelessWidget {
  const _PublishChip({required this.published});

  final bool published;

  @override
  Widget build(BuildContext context) {
    final status = published ? UiStatus.available : UiStatus.pending;
    return Chip(
      key: Key(published ? 'chip-published' : 'chip-draft'),
      visualDensity: VisualDensity.compact,
      avatar: Icon(published ? Icons.visibility_outlined : Icons.edit_note,
          size: 18, color: status.color(context)),
      label: Text(published ? 'منشورة للطلاب' : 'مسودة (مخفية عن الطلاب)'),
    );
  }
}

class _DetailPane extends ConsumerWidget {
  const _DetailPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(selectedProgramIdProvider);
    if (id == null) {
      return const EmptyView(
        icon: Icons.touch_app_outlined,
        title: 'اختر برنامجًا لتعديل خطته',
      );
    }
    return ProgramPlanView(
      key: ValueKey(id),
      programId: id,
      onDeleted: () => ref.read(selectedProgramIdProvider.notifier).set(null),
    );
  }
}

/// خطة برنامج واحد كصفحة كاملة (للموبايل والتابلت).
class ProgramPlanScreen extends ConsumerWidget {
  const ProgramPlanScreen({super.key, required this.programId});

  final int? programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('خطة البرنامج')),
      body: SafeArea(
        child: programId == null
            ? const EmptyView(icon: Icons.search_off, title: 'هذا البرنامج غير موجود')
            : ProgramPlanView(
                programId: programId!,
                onDeleted: () => context.pop(),
              ),
      ),
    );
  }
}
