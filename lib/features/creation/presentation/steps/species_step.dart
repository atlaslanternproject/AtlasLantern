// CREAZIONE GUIDATA — passo 3 SPECIE (mockup "crea-specie"). Le specie sono quelle visibili in
// Biblioteca; nel riquadro le scelte che i DATI della specie chiedono (creation_choices.dart):
// taglia se è a scelta (REG060), discendenza/lignaggio/retaggio, caratteristica per i suoi
// incantesimi, l'abilità di un tratto (Sensi acuti dell'Elfo, Abile dell'Umano) e, in righe
// chiuse, il talento Origini dell'Umano con le sue scelte. Nessun elenco a mano.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/domain/glossary.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../settings/provider/regional_provider.dart';
import '../../domain/creation_options.dart';
import '../../domain/creation_steps.dart';
import '../../domain/creation_view.dart';
import '../creation_choice_section.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../creation_names.dart';
import '../creation_panorama.dart';
import '../creation_widgets.dart';

class SpeciesStep extends ConsumerWidget {
  const SpeciesStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final names = CreationNames.of(context, view.catalog);
    final chosen = view.species;
    final data = view.speciesData;
    return CreationTwoPanes(
      main: CreationPickGrid(
        keyPrefix: 'creation-species',
        entries: creationEntries(view.catalog.ofType('species'), 'species', names.lang),
        maxColumns: 3,
        selected: {?chosen?.id},
        onPick: (e) => onChange((d) => d.withSpecies(e.id)),
      ),
      side: chosen == null
          ? null
          : CreationDetailCard(
              entry: chosen,
              scene: CreationScene.mountains,
              facts: [
                if (data != null && data.sizes.length == 1) l10n.characterSize(data.sizes.single.name),
                if (data != null) l10n.creationSpeed(ref.watch(atlasFormatsProvider).length(data.speed.toDouble())),
              ],
              children: [
                for (final c in view.choicesOf(CreationStep.specie))
                  if (c.id.startsWith('species.') || c.id.startsWith('speciesFeat.'))
                    CreationChoiceFold(key: ValueKey(c.id), view: view, choice: c, onChange: onChange)
                  else
                    CreationChoiceSection(view: view, choice: c, onChange: onChange, help: c.id == 'speciesSize' ? GlossaryTerm.size : null),
              ],
            ),
    );
  }
}
