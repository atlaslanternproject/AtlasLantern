// CREAZIONE GUIDATA — "Ti guido io" (mockup 04_taverna "crea-*", 29/12/2026): barra dei dieci
// passi, titolo e frase del passo, le scelte (un file per passo in steps/), la frase sulla bozza
// salvata solo su questo dispositivo, "Indietro" e "Avanti". Dentro la cornice dell'app: la
// barra in basso resta sempre. Le voci sono quelle visibili in Biblioteca (visibleCompendium).
// "Avanti" si accende quando il passo è completo (creation_steps.dart); dall'ultimo passo pronto
// dice che i passi 8–10 arrivano dopo. Telefono da 320 px con testo al 200%: tutto scorre.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/providers/compendium_providers.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/coming_soon.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../data/creation_draft_provider.dart';
import '../domain/creation_draft.dart';
import '../domain/creation_steps.dart';
import 'creation_step_bar.dart';
import 'steps/abilities_step.dart';
import 'steps/background_step.dart';
import 'steps/class_step.dart';
import 'steps/equipment_step.dart';
import 'steps/languages_step.dart';
import 'steps/species_step.dart';
import 'steps/spells_step.dart';

class CreationPage extends ConsumerWidget {
  const CreationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final draft = ref.watch(creationDraftProvider);
    final visible = ref.watch(visibleCompendiumProvider).value ?? const <CompendiumEntry>[];
    final byId = {for (final e in visible) e.id: e};
    final notifier = ref.read(creationDraftProvider.notifier);
    void change(CreationDraft Function(CreationDraft) f) => notifier.update(f);
    final step = CreationStep.values[draft.step.clamp(0, lastReadyStep.index)];
    final done = {for (final s in CreationStep.values) if (stepDone(s, draft, byId)) s};
    void open(CreationStep s) => change((d) => d.withStep(s.index));
    final body = switch (step) {
      CreationStep.classe => ClassStep(draft: draft, visible: visible, onChange: change),
      CreationStep.background => BackgroundStep(draft: draft, visible: visible, onChange: change),
      CreationStep.specie => SpeciesStep(draft: draft, visible: visible, onChange: change),
      CreationStep.lingue => LanguagesStep(draft: draft, visible: visible, onChange: change),
      CreationStep.caratteristiche => AbilitiesStep(draft: draft, visible: visible, onChange: change),
      CreationStep.equipaggiamento => EquipmentStep(draft: draft, visible: visible, onChange: change),
      CreationStep.incantesimi => SpellsStep(draft: draft, visible: visible, onChange: change),
      _ => const SizedBox(),
    };
    final last = step == lastReadyStep;
    return AtlasFixedHeaderPage(
      title: l10n.creationTitle,
      onBack: () => context.pop(),
      contentWidth: (available) => AtlasLayout.creationContentWidth(available, screenWidth: MediaQuery.sizeOf(context).width),
      body: Builder(builder: (context) {
        final inset = AtlasPageInset.of(context);
        return ListView(
          key: const Key('creation-list'),
          padding: EdgeInsets.fromLTRB(inset, 0, inset, AtlasSpacing.lg),
          children: [
            CreationStepBar(current: step, done: done, onOpen: open),
            const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.creationStepName(step.name), style: AtlasText.pageTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
            Text(l10n.creationStepHint(step.name), style: AtlasText.body.copyWith(color: p.textSecondary)),
            const SizedBox(height: AtlasSpacing.md),
            body,
            const SizedBox(height: AtlasSpacing.md),
            Row(children: [
              Icon(Icons.check, size: 18, color: p.success),
              const SizedBox(width: AtlasSpacing.sm),
              Expanded(child: Text(l10n.creationDraftNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary))),
            ]),
            const SizedBox(height: AtlasSpacing.md),
            Wrap(alignment: WrapAlignment.end, spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
              OutlinedButton(
                key: const Key('creation-back'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(120, AtlasLayout.minTouchTarget)),
                onPressed: step.index == 0 ? () => context.pop() : () => open(CreationStep.values[step.index - 1]),
                child: Text(l10n.creationBack),
              ),
              FilledButton(
                key: const Key('creation-next'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(120, AtlasLayout.minTouchTarget),
                  backgroundColor: p.gold,
                  foregroundColor: p.background,
                ),
                onPressed: !done.contains(step)
                    ? null
                    : last
                        ? () => showComingSoon(context, message: l10n.creationStepComing)
                        : () => open(CreationStep.values[step.index + 1]),
                child: Text(l10n.creationNext),
              ),
            ]),
          ],
        );
      }),
    );
  }
}
