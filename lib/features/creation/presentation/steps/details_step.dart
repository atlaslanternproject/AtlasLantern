// CREAZIONE GUIDATA — passo 9 DETTAGLI (disegno "crea-dettagli"): il nome (l'unico testo
// obbligatorio, massimo 40 caratteri; lo chiede il Riepilogo), Tratti caratteriali, Ideali, Legami,
// Difetti, Storia, Alleati e organizzazioni e l'Allineamento (i nove della regola REG128, nessuno
// già scelto). Sono parole del giocatore: l'app non propone mai un testo. Sul telefono Allineamento
// e Alleati sono righe chiuse; sul computer stanno nella colonna a destra.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../characters/domain/character_limits.dart';
import '../../../characters/domain/character_story.dart';
import '../../domain/creation_view.dart';
import '../creation_chips.dart';
import '../creation_choice_section.dart';
import '../creation_frame.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import 'appearance_step.dart';
import '../creation_theme.dart';

class DetailsStep extends StatelessWidget {
  const DetailsStep({super.key, required this.view, required this.onChange, required this.onWrite});

  final CreationView view;
  final DraftChange onChange;
  final DraftChange onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final wide = AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.computer;
    final phone = AtlasLayout.isPhone(context);
    final space = phone ? AtlasSpacing.sm : AtlasSpacing.md;
    final gap = SizedBox(height: space);
    Widget field(String id, int lines, {bool framed = true}) => StoryField(id: id, view: view, onWrite: onWrite, lines: lines, framed: framed);

    final chosen = view.draft.story[storyAlignment];
    final alignment = CreationChips(
      keyPrefix: 'creation-alignment',
      columns: 3,
      options: [for (final c in alignmentCodes) CreationOption(c, names.alignment(c))],
      selected: [?chosen],
      onChanged: (l) => onChange((d) => d.withStory(storyAlignment, l.firstOrNull ?? '')),
    );
    final allies = view.draft.story['allies'];
    final note = Text(l10n.creationDetailsNote, style: AtlasText.subtitle.copyWith(color: p.textSecondary));
    final side = wide
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CreationCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(l10n.creationStoryLabel(storyAlignment), textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.gold, fontWeight: FontWeight.bold).withTitleFont(context)),
                const SizedBox(height: AtlasSpacing.sm),
                alignment,
              ]),
            ),
            gap,
            field('allies', 3),
            gap,
            note,
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AtlasFoldRow(
              key: const Key('creation-fold-alignment'),
              title: l10n.creationStoryLabel(storyAlignment),
              preview: chosen == null ? l10n.creationOptional : names.alignment(chosen),
              child: alignment,
            ),
            const SizedBox(height: AtlasSpacing.sm),
            AtlasFoldRow(
              key: const Key('creation-fold-allies'),
              title: l10n.creationStoryLabel('allies'),
              preview: allies ?? l10n.creationOptional,
              child: field('allies', 3, framed: false),
            ),
            const SizedBox(height: AtlasSpacing.sm),
            note,
          ]);

    return CreationTwoPanes(
      side: side,
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CreationTextFrame(
          key: const Key('creation-name'),
          label: l10n.creationNameLabel,
          value: view.draft.name,
          max: maxCharacterNameLength,
          onChanged: (t) => onWrite((d) => d.withName(t)),
        ),
        gap,
        LayoutBuilder(builder: (context, c) {
          final columns = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1)) ? 1 : 2;
          final width = (c.maxWidth - AtlasSpacing.md * (columns - 1)) / columns;
          return Wrap(spacing: AtlasSpacing.md, runSpacing: space, children: [
            for (final id in const ['personality', 'ideals', 'bonds', 'flaws']) SizedBox(width: width, child: field(id, phone ? 2 : 3)),
          ]);
        }),
        gap,
        field('backstory', phone ? 2 : 4),
      ]),
    );
  }
}
