// CREAZIONE GUIDATA — passo 3 SPECIE (mockup "crea-specie"). Le specie sono quelle visibili in
// Biblioteca; nel riquadro le scelte che i DATI della specie chiedono (speciesChoices): taglia
// se è a scelta (REG060), discendenza/lignaggio/retaggio, caratteristica per i suoi incantesimi,
// l'abilità di un tratto (es. Sensi acuti dell'Elfo, Abile dell'Umano). Nessun elenco a mano.
// Il talento Origini in più dell'Umano si sceglierà con i talenti (in arrivo).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../features/settings/provider/regional_provider.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_draft.dart';
import '../../domain/creation_options.dart';
import '../creation_detail_card.dart';
import '../creation_layout.dart';
import '../../../../compendium/domain/glossary.dart';
import '../creation_widgets.dart';

class SpeciesStep extends ConsumerWidget {
  const SpeciesStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formats = ref.watch(atlasFormatsProvider);
    final lang = Localizations.localeOf(context).languageCode;
    String name(String id) => visible.where((e) => e.id == id).firstOrNull?.displayName(lang) ?? id;
    final species = creationEntries(visible, 'species', lang);
    final chosen = species.where((e) => e.id == draft.speciesId).firstOrNull;
    Widget? detail;
    if (chosen != null) {
      final c = speciesChoices(chosen, visible);
      final data = SpeciesData.fromData(chosen.data);
      detail = CreationDetailCard(
        entry: chosen,
        facts: [
          if (data != null && c.sizes.isEmpty) l10n.characterSize(data.sizes.single.name),
          if (data != null) l10n.creationSpeed(formats.length(data.speed.toDouble())),
        ],
        children: [
          if (c.sizes.isNotEmpty) ...[
            CreationSectionTitle(l10n.characterFormSize, help: GlossaryTerm.size),
            CreationChips(
              keyPrefix: 'creation-size',
              options: [for (final z in c.sizes) (z, l10n.characterSize(z))],
              selected: [?draft.speciesSize],
              onChanged: (l) => onChange((d) => d.withSpeciesChoice(size: l.firstOrNull)),
            ),
          ],
          if (c.options.isNotEmpty) ...[
            CreationSectionTitle(l10n.creationSpeciesOption),
            CreationChips(
              keyPrefix: 'creation-option',
              options: [for (final o in c.options) (o, l10n.speciesOptionName(o))],
              selected: [?draft.speciesOption],
              onChanged: (l) => onChange((d) => d.withSpeciesChoice(option: l.firstOrNull)),
            ),
          ],
          if (c.spellAbility.isNotEmpty) ...[
            CreationSectionTitle(l10n.compSpeciesSpellAbility),
            CreationChips(
              keyPrefix: 'creation-spell-ability',
              options: [for (final a in c.spellAbility) (a, name(a))],
              selected: [?draft.speciesSpellAbility],
              onChanged: (l) => onChange((d) => d.withSpeciesChoice(spellAbility: l.firstOrNull)),
            ),
          ],
          if (c.skills != null) ...[
            CreationSectionTitle(l10n.creationSpeciesSkill),
            CreationChips(
              keyPrefix: 'creation-species-skill',
              options: [for (final s in c.skills!) (s, name(s))],
              selected: [?draft.speciesSkill],
              onChanged: (l) => onChange((d) => d.withSpeciesChoice(skill: l.firstOrNull)),
            ),
          ],
        ],
      );
    }
    return CreationTwoPanes(
      main: CreationPickGrid(
        keyPrefix: 'creation-species',
        entries: species,
        maxColumns: 3,
        selected: {?draft.speciesId},
        onPick: (e) => onChange((d) => d.withSpecies(e.id)),
      ),
      side: detail,
    );
  }
}
