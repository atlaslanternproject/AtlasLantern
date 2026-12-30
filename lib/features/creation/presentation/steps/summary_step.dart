// CREAZIONE GUIDATA — passo 10 RIEPILOGO (disegno "crea-riepilogo"): una riga per passo con la
// scelta fatta e il segno (toccandola si torna al passo), poi ciò che manca o va cambiato con
// "Vai", e il riquadro del personaggio con i quattro numeri. "Conferma" è in creation_confirm.dart.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_hero_card.dart';
import '../creation_layout.dart';
import '../creation_missing_text.dart';
import '../creation_names.dart';
import '../creation_notice.dart';
import '../creation_theme.dart';

class SummaryStep extends StatelessWidget {
  const SummaryStep({super.key, required this.view, required this.onOpen});

  final CreationView view;
  final ValueChanged<CreationStep> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    // Aspetto e Dettagli in una riga sola, come nel disegno (si apre Dettagli: lì c'è il nome).
    final steps = [for (final s in CreationStep.values) if (s != CreationStep.aspetto && s != CreationStep.riepilogo) s];
    return CreationTwoPanes(
      side: CreationHeroCard(view: view),
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CreationCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.creationSummaryTitle, style: AtlasText.optionTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
            for (final (i, s) in steps.indexed) ...[
              if (i > 0) Divider(height: 1, color: p.border),
              _row(context, s, names),
            ],
          ]),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        CreationProblems(view: view, onOpen: onOpen),
        CreationMissingList(view: view, onOpen: onOpen),
      ]),
    );
  }

  Widget _row(BuildContext context, CreationStep s, CreationNames names) {
    final l10n = context.l10n;
    final p = context.atlas;
    final done = view.done.contains(s) && (s != CreationStep.dettagli || hasName(view.draft.name));
    final title = s == CreationStep.dettagli ? l10n.creationLooksAndDetails : l10n.creationStepName(s.name);
    return Semantics(
      button: true,
      child: InkWell(
        key: Key('creation-summary-${s.name}'),
        onTap: () => onOpen(s),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AtlasLayout.isPhone(context) ? AtlasSpacing.xs : AtlasSpacing.sm),
            child: Row(children: [
              Icon(done ? Icons.check : Icons.warning_amber_rounded, color: done ? p.success : p.gold, semanticLabel: done ? l10n.creationStepDone : l10n.creationStepProblem),
              const SizedBox(width: AtlasSpacing.sm2),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                  Text(names.summary(view, s, done), style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
