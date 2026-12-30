// CREAZIONE — dalla bozza al PERSONAGGIO (schema 2), funzione UNICA per "Ti guido io", Scheda
// veloce, Casuale e Pronti (30/12/2026). Forma: docs/decisioni/SCHEMA-PERSONAGGIO-2.md.
// - `abilities` sono i punteggi della serie PRIMA degli aumenti; gli aumenti stanno nel background;
// - le scelte dei privilegi vanno nella classe, quelle dei talenti nel loro talento;
// - gli oggetti, le dotazioni e le monete li mette creation_inventory.dart.
// Si chiama solo con la bozza completa (stepDone del Riepilogo). Solo Dart puro.
import 'dart:math';
import '../../../rules/rules.dart';
import '../../characters/domain/character.dart';
import 'creation_choice.dart';
import 'creation_choices.dart';
import 'creation_inventory.dart';
import 'creation_options.dart';
import 'creation_view.dart';

/// [id] = documento del personaggio; [lang] = lingua dei nomi degli oggetti senza scheda.
Character characterFromDraft(CreationView v, {required String id, required String lang, Random? random}) {
  final d = v.draft;
  final sizes = v.speciesData!.sizes;
  final base = CharacterBase(
    name: d.name.trim(),
    size: speciesSize(v.speciesData!, chosen: sizes.where((s) => s.name == d.speciesSize).firstOrNull) ?? sizes.first,
    abilities: {for (final a in Ast.values) a: d.scores[a.code]!},
    build: CharacterBuild(
      abilityMethod: 'standard',
      species: SpeciesPick(d.speciesId!, option: d.speciesOption, spellAbility: d.speciesSpellAbility, skill: d.speciesSkill),
      background: BackgroundPick(d.backgroundId!, increase: d.bgIncrease, tool: d.bgTool),
      languages: [
        for (final e in v.catalog.ofType('language')) if (isEveryCharacterLanguage(e.data)) e.id,
        ...d.languages,
      ],
      classes: [
        ClassPick(d.classId!, skills: d.classSkills, hp: [v.classData!.hitDie], choices: _classChoices(v)),
      ],
      feats: _feats(v),
      spells: SpellPicks(cantrips: d.cantrips, prepared: d.prepared, book: d.book),
      classEquipment: d.classEquipment,
      backgroundEquipment: d.bgEquipment,
    ),
    story: {for (final MapEntry(:key, :value) in d.story.entries) if (value.trim().isNotEmpty) key: value.trim()},
  );
  return withStartingEquipment(Character(id: id, base: base), v, lang: lang, random: random);
}

/// Talenti scelti con un privilegio della classe (es. Stile di combattimento): scelta → codici.
Iterable<CreationChoice> _classFeats(CreationView v) => v.choices.where((c) => c.id.startsWith('class.') && c.kind == ChoiceKind.feat);

Map<String, List<String>> _classChoices(CreationView v) => {
      for (final c in v.choices)
        if (c.id.startsWith('class.') && !_classFeats(v).any((f) => c.id.startsWith('${f.id}_')) && v.draft.picks(c.id).isNotEmpty)
          c.id.substring('class.'.length): v.draft.picks(c.id),
    };

List<FeatPick> _feats(CreationView v) {
  Map<String, List<String>> choices(String prefix, {String? list}) => {
        if (list != null) 'spellList': [list],
        for (final c in v.choices)
          if (c.id.startsWith(prefix) && v.draft.picks(c.id).isNotEmpty) c.id.substring(prefix.length): v.draft.picks(c.id),
      };
  final bg = v.background!;
  return [
    if (backgroundFeat(bg) case final f?) FeatPick(f, source: FeatSource.background, level: creationLevel, choices: choices('bgFeat.', list: backgroundFeatList(bg))),
    for (final f in v.draft.picks('species.feat')) FeatPick(f, source: FeatSource.species, level: creationLevel, choices: choices('speciesFeat.')),
    for (final c in _classFeats(v))
      for (final f in v.draft.picks(c.id)) FeatPick(f, source: FeatSource.classFeature, level: creationLevel, choices: choices('${c.id}_')),
  ];
}
