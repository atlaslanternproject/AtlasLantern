// CREAZIONE GUIDATA — passo 2 BACKGROUND (mockup "crea-background"). I background sono quelli
// visibili in Biblioteca (SRD: 4; gli altri arrivano dal pacchetto del gruppo). Ogni riga dice
// quali caratteristiche aumenta e quale talento dà (dai dati della voce). Nel riquadro: se alza
// la primaria della classe scelta lo si dice (calcolato dai dati), abilità, talento e strumento,
// lo strumento a scelta, gli aumenti (creation_increase.dart) e le scelte del talento.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../domain/creation_options.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_detail_card.dart';
import '../creation_increase.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import '../creation_panorama.dart';
import '../creation_row_card.dart';

class BackgroundStep extends StatelessWidget {
  const BackgroundStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    final backgrounds = creationEntries(view.catalog.ofType('background'), 'background', names.lang);
    final chosen = view.background;
    return CreationTwoPanes(
      main: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final b in backgrounds) ...[
          CreationRowCard(
            key: Key('creation-background-${b.id}'),
            entry: b,
            lines: [
              l10n.creationIncreases(backgroundAbilityCodes(b).map(l10n.ruleAbilityAbbr).join(l10n.compSpeciesOr)),
              if (backgroundFeat(b) case final f?) l10n.creationFeat(names.entry(f)),
            ],
            selected: b.id == chosen?.id,
            onTap: () => onChange((d) => d.withBackground(b.id)),
          ),
          if (b != backgrounds.last) const SizedBox(height: AtlasSpacing.sm),
        ],
      ]),
      side: chosen == null ? null : _detail(context, names, chosen),
    );
  }

  Widget _detail(BuildContext context, CreationNames names, CompendiumEntry bg) {
    final l10n = context.l10n;
    final cls = view.cls;
    final raised = cls == null ? const <String>[] : [for (final a in backgroundAbilityCodes(bg)) if (classPrimary(cls).contains(a)) a];
    final tools = backgroundToolChoice(bg);
    return CreationDetailCard(
      entry: bg,
      scene: CreationScene.study,
      facts: [
        for (final s in backgroundSkills(bg)) names.entry(s),
        if (backgroundFeat(bg) case final f?) l10n.creationFeat(names.entry(f)),
        if (tools.length == 1) names.entry(tools.single),
      ],
      children: [
        if (raised.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AtlasSpacing.sm),
            child: Row(key: const Key('creation-suits'), children: [
              Icon(Icons.star, color: context.atlas.gold, size: 20),
              const SizedBox(width: AtlasSpacing.sm),
              Expanded(
                child: Text(
                  l10n.creationSuits(cls!.displayName(names.lang), raised.map(l10n.creationTheAbility).join(l10n.creationAnd)),
                  style: AtlasText.body.copyWith(color: context.atlas.textPrimary),
                ),
              ),
            ]),
          ),
        if (view.choice('bgTool') case final c?) CreationChoiceSection(view: view, choice: c, onChange: onChange),
        CreationIncrease(
          key: ValueKey('increase-${bg.id}'),
          abilities: backgroundAbilityCodes(bg),
          value: view.draft.bgIncrease,
          onChanged: (m) => onChange((d) => d.withIncrease(m)),
        ),
        for (final c in view.choicesOf(CreationStep.background))
          if (c.id != 'bgTool') CreationChoiceFold(key: ValueKey(c.id), view: view, choice: c, onChange: onChange),
      ],
    );
  }
}
