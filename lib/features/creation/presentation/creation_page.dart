// CREAZIONE GUIDATA — "Ti guido io" (mockup 04_taverna "crea-*"): barra dei dieci passi, titolo e
// frase del passo, ciò che c'è da sistemare (doppioni), le scelte (un file per passo in steps/),
// la frase sulla bozza salvata solo su questo dispositivo, "Indietro" e "Avanti" (a metà
// larghezza sul telefono, a destra sul computer). Dentro la cornice dell'app: la barra in basso
// resta sempre. "Avanti" si accende quando il passo è completo (creation_steps.dart).
// Telefono da 320 px con testo al 200%: tutto scorre e i pulsanti vanno uno sotto l'altro.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../core/widgets/layout/atlas_page_inset.dart';
import '../data/creation_draft_provider.dart';
import '../data/creation_view_provider.dart';
import '../domain/creation_steps.dart';
import 'creation_buttons.dart';
import 'creation_confirm.dart';
import 'creation_draft_guard.dart';
import 'creation_draft_note.dart';
import 'creation_notice.dart';
import 'creation_step_bar.dart';
import 'creation_step_body.dart';
import 'creation_theme.dart';

class CreationPage extends ConsumerWidget {
  const CreationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final view = ref.watch(creationViewProvider);
    final step = CreationStep.values[view.draft.step.clamp(0, CreationStep.values.length - 1)];
    void open(CreationStep s) => ref.read(creationDraftProvider.notifier).update((d) => d.withStep(s.index));
    final last = step == CreationStep.riepilogo;
    final phone = AtlasLayout.isPhone(context);
    final gap = SizedBox(height: phone ? AtlasSpacing.sm : AtlasSpacing.md);
    return CreationDraftGuard(
      child: CreationTheme(child: AtlasFixedHeaderPage(
      compactOnPhone: true,
      title: l10n.creationTitle,
      onBack: () => context.pop(),
      contentWidth: (available) => AtlasLayout.creationContentWidth(available, screenWidth: MediaQuery.sizeOf(context).width),
      body: Builder(builder: (context) {
        final inset = AtlasPageInset.of(context);
        return ListView(
          key: const Key('creation-list'),
          padding: EdgeInsets.fromLTRB(inset, 0, inset, phone ? AtlasSpacing.sm2 : AtlasSpacing.lg),
          children: [
            CreationStepBar(current: step, done: view.done, problems: {for (final x in view.problems) x.choice.step}, onOpen: open),
            if (!phone) const SizedBox(height: AtlasSpacing.sm),
            Text(l10n.creationStepName(step.name), style: (phone ? AtlasText.cardTitle : AtlasText.pageTitle).copyWith(color: p.textPrimary).withTitleFont(context)),
            Text(l10n.creationStepHint(step.name), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
            SizedBox(height: phone ? AtlasSpacing.sm2 : AtlasSpacing.md),
            // Nel Riepilogo gli avvisi stanno sotto l'elenco dei passi.
            if (!last) CreationProblems(view: view, current: step, onOpen: open),
            KeyedSubtree(
              key: ValueKey(step),
              child: creationStepBody(
                step,
                view,
                change: (f) => changeDraft(ref, f),
                write: (f) => ref.read(creationDraftProvider.notifier).updateLater(f),
                open: open,
              ),
            ),
            gap,
            const CreationDraftNote(),
            gap,
            if (last)
              CreationConfirm(view: view, onBack: () => open(CreationStep.dettagli))
            else
              CreationButtons(
                onBack: step.index == 0 ? () => context.pop() : () => open(CreationStep.values[step.index - 1]),
                nextLabel: l10n.creationNext,
                onNext: view.done.contains(step) ? () => open(CreationStep.values[step.index + 1]) : null,
              ),
          ],
        );
      }),
      )),
    );
  }
}
