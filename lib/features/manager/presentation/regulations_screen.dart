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
import '../../../core/l10n/l10n.dart';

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
        selection: ref.watch(selectedProgramIdProvider),
        onClose: () => ref.read(selectedProgramIdProvider.notifier).set(null),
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
                    ..showSnackBar(
                      SnackBar(
                        content: Text(context.l10n.theRegulationWasCreatedAs),
                      ),
                    );
                }
              },
              icon: const Icon(Icons.auto_awesome_motion_outlined),
              label: Text(context.l10n.newRegulationWithAPlan),
            ),
            OutlinedButton.icon(
              key: const Key('new-regulation-empty'),
              onPressed: () => showRegulationFormDialog(context),
              icon: const Icon(Icons.add),
              label: Text(context.l10n.emptyRegulation),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (regulations.isEmpty)
          SizedBox(
            height: 320,
            child: EmptyView(
              icon: Icons.gavel_outlined,
              title: context.l10n.noRegulations,
              message: context.l10n.createARegulationThenAdd,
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
      title: publish
          ? context.l10n.publishTheRegulation
          : context.l10n.hideTheRegulation,
      message: publish
          ? context.l10n.studentsOfProgramsWillSee(regulation.displayName)
          : context.l10n.studentsOfProgramsWontSee(regulation.displayName),
      confirmLabel: publish ? context.l10n.publish : context.l10n.hide,
      destructive: !publish,
    );
    if (!confirmed || !context.mounted) return;
    await runRegistrationAction(
      context,
      action: () => ref
          .read(catalogActionsProvider)
          .setRegulationPublished(regulation.id, publish),
      successMessage: publish
          ? context.l10n.theRegulationWasPublishedTo
          : context.l10n.theRegulationWasHiddenFrom,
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
              title: Text(
                regulation.displayName,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                [
                  regulation.code,
                  if (regulation.effectiveYear != null)
                    '${regulation.effectiveYear}',
                  studySystemLabel(regulation.studySystem),
                  if (regulation.courseCount != null)
                    context.l10n.regulationCoursesN(regulation.courseCount!),
                  regulation.limitsLabel,
                  regulation.rulesLabel,
                  regulation.gradingLabel,
                ].join(' · '),
              ),
              trailing: IconButton(
                tooltip: context.l10n.editTheRegulation,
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
                    icon: Icon(
                      regulation.isPublished
                          ? Icons.visibility_off_outlined
                          : Icons.publish_outlined,
                    ),
                    label: Text(
                      regulation.isPublished
                          ? context.l10n.hideFromStudents
                          : context.l10n.publishToStudents,
                    ),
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
                title: Text(p.displayName),
                subtitle: Text('${p.code} · ${creditsLabel(p.totalCredits)}'),
                onTap: () => sideBySide
                    ? ref.read(selectedProgramIdProvider.notifier).set(p.id)
                    : context.push(
                        '/admin/manage/regulations/programs/${p.id}',
                      ),
              ),
            if (programs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Text(
                  context.l10n.thereAreNoProgramsIn,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    // برنامج بخطته من ورقة Excel/CSV: الورقة الأول ثم بيانات البرنامج
                    TextButton.icon(
                      key: Key('program-wizard-${regulation.id}'),
                      onPressed: () async {
                        final created = await showAddProgramWizard(
                          context,
                          regulation,
                        );
                        if (created && context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.l10n.theProgramWasCreatedWithPlan,
                                ),
                              ),
                            );
                        }
                      },
                      icon: const Icon(Icons.upload_file),
                      label: Text(context.l10n.newProgramWithAPlan),
                    ),
                    TextButton.icon(
                      key: Key('program-empty-${regulation.id}'),
                      onPressed: () => showProgramFormDialog(
                        context,
                        regulationId: regulation.id,
                        onSaved: (id) => ref
                            .read(selectedProgramIdProvider.notifier)
                            .set(id),
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(context.l10n.newProgram),
                    ),
                  ],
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
      avatar: Icon(
        published ? Icons.visibility_outlined : Icons.edit_note,
        size: 18,
        color: status.color(context),
      ),
      label: Text(
        published
            ? context.l10n.publishedToStudents
            : context.l10n.draftHiddenFromStudents,
      ),
    );
  }
}

class _DetailPane extends ConsumerWidget {
  const _DetailPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(selectedProgramIdProvider);
    if (id == null) {
      return EmptyView(
        icon: Icons.touch_app_outlined,
        title: context.l10n.selectAProgramToEdit,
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
      appBar: AppBar(title: Text(context.l10n.programPlan)),
      body: SafeArea(
        child: programId == null
            ? EmptyView(
                icon: Icons.search_off,
                title: context.l10n.thisProgramDoesntExist,
              )
            : ProgramPlanView(
                programId: programId!,
                onDeleted: () => context.pop(),
              ),
      ),
    );
  }
}
