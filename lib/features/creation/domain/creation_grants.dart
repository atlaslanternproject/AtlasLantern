// CREAZIONE — cosa il personaggio ha già e da dove arriva (30/12/2026): ciò che danno da soli
// classe, background, specie e privilegi ([fixedGrants]) e ciò che danno le scelte fatte
// ([chosenGrants]). Lo legge solo creation_view.dart. Solo Dart puro.
import '../../../rules/rules.dart';
import 'creation_catalog.dart';
import 'creation_choice.dart';
import 'creation_choices.dart';
import 'creation_draft.dart';
import 'creation_options.dart';
import 'creation_steps.dart';

List<CreationGrant> fixedGrants(CreationDraft d, CreationCatalog c) {
  final out = <CreationGrant>[
    for (final l in c.ofType('language'))
      if (isEveryCharacterLanguage(l.data)) CreationGrant(GrantKind.language, l.id, GrantSource.tutti, CreationStep.lingue),
  ];
  if (c.entry(d.classId, 'class') case final e?) {
    for (final t in ((e.data['tools'] as Map?)?['ids'] as List?) ?? const []) {
      out.add(CreationGrant(GrantKind.tool, '$t', GrantSource.classe, CreationStep.classe));
    }
    if (c.classData(e.id) case final data?) {
      for (final g in classGrantsNow(d, data)) {
        out.addAll([
          for (final l in g.languages) CreationGrant(GrantKind.language, l, GrantSource.privilegio, CreationStep.classe),
          for (final s in g.spells) CreationGrant(GrantKind.spell, s, GrantSource.privilegio, CreationStep.classe),
        ]);
      }
    }
  }
  if (c.entry(d.backgroundId, 'background') case final bg?) {
    CreationGrant g(GrantKind k, String id) => CreationGrant(k, id, GrantSource.background, CreationStep.background);
    final tools = backgroundToolChoice(bg);
    out.addAll([
      for (final s in backgroundSkills(bg)) g(GrantKind.skill, s),
      if (tools.length == 1) g(GrantKind.tool, tools.single),
      if (backgroundFeat(bg) case final f?) g(GrantKind.feat, f),
      if (backgroundFeatList(bg) case final l?) g(GrantKind.spellList, l),
    ]);
  }
  if (c.entry(d.speciesId, 'species') case final sp?) {
    for (final s in speciesSpellsNow(c.speciesData(sp.id), d.speciesOption)) {
      out.add(CreationGrant(s.startsWith('CAN') ? GrantKind.cantrip : GrantKind.spell, s, GrantSource.specie, CreationStep.specie));
    }
  }
  return out;
}

/// Trucchetti e incantesimi che la specie dà al 1° livello (tratti e opzione scelta).
List<String> speciesSpellsNow(SpeciesData? s, String? option) => [
      if (s != null)
        for (final byLevel in [for (final t in s.traits) t.spells, ?s.option(option)?.spells])
          for (final MapEntry(:key, :value) in byLevel.entries)
            if (key <= creationLevel) ...value,
    ];

List<CreationGrant> chosenGrants(CreationDraft d, List<CreationChoice> choices) => [
      for (final ch in choices)
        // Il libro non dà incantesimi pronti: li dà la scelta dei preparati.
        if (ch.id != 'book')
          for (final code in d.picks(ch.id))
            if (ch.grantKind(code) case final k?) CreationGrant(k, code, ch.source, ch.step, slot: ch.id),
    ];
