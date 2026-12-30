// CREAZIONE — i NOMI di tutto ciò che si sceglie, UNICO posto (30/12/2026): voci del compendio,
// opzioni dei privilegi (nome nei dati della classe), opzioni delle specie (nome nei dati della
// specie, IT/EN, anche private; senza: testi dell'app), taglie, liste di incantesimi; e il
// titolo di ogni scelta. Se compare un codice invece di un nome: è qui.
import 'package:flutter/widgets.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../l10n/app_localizations.dart';
import '../../../rules/rules.dart';
import '../domain/creation_catalog.dart';
import '../domain/creation_choice.dart';
import '../domain/creation_choices.dart';
import '../domain/creation_steps.dart';
import '../domain/creation_view.dart';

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

  /// Nome di una discendenza, di un lignaggio o di un retaggio (nei dati, altrimenti nei testi).
  String speciesOption(SpeciesOption o) {
    final own = switch (o.raw['name']) { final Map n => _local({for (final e in n.entries) '${e.key}': '${e.value}'}), _ => '' };
    return own.isEmpty ? l10n.speciesOptionName(o.code) : own;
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
        'subclass' => l10n.levelSubclass,
        _ => switch (_local(c.title)) {
            '' => l10n.creationClassTools,
            final name when c.kind == ChoiceKind.option || c.kind == ChoiceKind.feat || c.kind == ChoiceKind.weapon => name,
            final name => l10n.creationChoiceTitle(name, l10n.creationChoiceWhat(c.kind.name)),
          },
      };

  /// "Umano, Mago 1, Sapiente": solo ciò che è già scelto.
  String who(CreationView v) => [
        if (v.species case final e?) e.displayName(lang),
        if (v.cls case final e?) l10n.creationClassLevel(e.displayName(lang), creationLevel),
        if (v.background case final e?) e.displayName(lang),
      ].join(', ');

  /// "Nano Guerriero": un personaggio senza nome (Casuale e Pronti).
  String hero(CreationView v) => l10n.creationHeroName(v.species?.displayName(lang) ?? '', v.cls?.displayName(lang) ?? '');

  /// Nome di un allineamento, dai dati della regola REG128.
  String alignment(String code) {
    for (final a in ((catalog.byId['REG128']?.data['alignments'] as List?) ?? const []).whereType<Map>()) {
      if (a['code'] == code && a['name'] is Map) return _local({for (final e in (a['name'] as Map).entries) '${e.key}': '${e.value}'});
    }
    return code;
  }

  /// La scelta fatta nel passo [s], in una riga (Riepilogo e Scheda veloce).
  String summary(CreationView v, CreationStep s, bool done) {
    final state = done ? l10n.creationAllSet : l10n.creationToFinish;
    return switch (s) {
      CreationStep.classe => v.cls == null ? state : l10n.creationClassLevel(v.cls!.displayName(lang), creationLevel),
      CreationStep.background => v.background?.displayName(lang) ?? state,
      CreationStep.specie => v.species == null ? state : [v.species!.displayName(lang), for (final o in v.draft.picks('speciesOption')) option(v.choice('speciesOption')!, o)].join(', '),
      CreationStep.lingue => [
          for (final e in catalog.ofType('language')) if (isEveryCharacterLanguage(e.data)) e.displayName(lang),
          for (final x in v.draft.languages) entry(x),
        ].join(', '),
      CreationStep.incantesimi when v.cls != null && v.choicesOf(s).isEmpty => l10n.creationNoSpellsShort,
      _ => state,
    };
  }

  String from(CreationGrant g) => l10n.creationFrom(g.source.name);
}
