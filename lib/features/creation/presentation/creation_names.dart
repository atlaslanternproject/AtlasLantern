// CREAZIONE — i NOMI di tutto ciò che si sceglie, UNICO posto (30/12/2026): voci del compendio,
// opzioni dei privilegi (nome nei dati della classe), opzioni delle specie (nome nei dati della
// specie, IT/EN, anche private; senza: testi dell'app), taglie, liste di incantesimi; e il
// titolo di ogni scelta. Se compare un codice invece di un nome: è qui.
import 'package:flutter/widgets.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/creation_catalog.dart';
import '../domain/creation_choice.dart';

class CreationNames {
  CreationNames.of(BuildContext context, this.catalog)
      : l10n = context.l10n,
        lang = Localizations.localeOf(context).languageCode;

  final AppLocalizations l10n;
  final String lang;
  final CreationCatalog catalog;

  /// Nome di una voce del compendio.
  String entry(String id) => catalog.byId[id]?.displayName(lang) ?? (id.startsWith('AST') ? l10n.ruleAbilityName(id) : id);

  String _local(Map<String, String> names) => names[lang] ?? names['it'] ?? names['en'] ?? '';

  /// Nome di [code] dentro la scelta [c].
  String option(CreationChoice c, String code) {
    if (c.optionNames[code] case final n? when _local(n).isNotEmpty) return _local(n);
    return switch (c.id) {
      'speciesSize' => l10n.characterSize(code),
      'speciesOption' => l10n.speciesOptionName(code),
      _ => c.kind == ChoiceKind.spellList ? l10n.compClassName(code) : entry(code),
    };
  }

  /// Titolo della scelta: "Iniziato alla magia: trucchetti", "Stile di combattimento"…
  String title(CreationChoice c) => switch (c.id) {
        'classSkills' => l10n.creationClassSkills,
        'bgTool' => l10n.creationTool,
        'speciesSize' => l10n.characterFormSize,
        'speciesOption' => l10n.creationSpeciesOption,
        'speciesSpellAbility' => l10n.compSpeciesSpellAbility,
        'speciesSkill' => l10n.creationSpeciesSkill,
        'species.feat' => l10n.creationSpeciesFeat,
        'languages' => l10n.creationLanguagesStandard,
        'cantrips' => l10n.creationCantrips,
        'book' => l10n.creationSpellbook,
        'prepared' => l10n.creationPreparedSpells,
        _ => switch (_local(c.title)) {
            '' => l10n.creationClassTools,
            final name when c.kind == ChoiceKind.option || c.kind == ChoiceKind.feat || c.kind == ChoiceKind.weapon => name,
            final name => l10n.creationChoiceTitle(name, l10n.creationChoiceWhat(c.kind.name)),
          },
      };

  String from(CreationGrant g) => l10n.creationFrom(g.source.name);
}
