// SALI DI LIVELLO — ciò che il personaggio ha già (30/12/2026), con la provenienza: serve a non
// far scegliere due volte la stessa cosa e a sapere che cosa si può sostituire. Legge il
// personaggio con gli stessi calcoli della scheda (domain/sheet/). Solo Dart puro.
import '../../../../rules/incantesimi/spell_action.dart' show spellActionType;
import '../../../creation/domain/creation_catalog.dart';
import '../../../creation/domain/creation_choice.dart';
import '../../../creation/domain/creation_options.dart';
import '../../../creation/domain/creation_steps.dart';
import '../character.dart';
import '../sheet/sheet_build.dart';
import '../sheet/sheet_skills.dart';
import '../sheet/sheet_spells.dart';

GrantSource _source(SpellOrigin o) => switch (o) {
      SpellOrigin.classe => GrantSource.classe,
      SpellOrigin.specie => GrantSource.specie,
      SpellOrigin.talento => GrantSource.talento,
      _ => GrantSource.privilegio,
    };

/// Competenze, lingue, talenti, liste e incantesimi del personaggio [base].
List<CreationGrant> ownedGrants(CharacterBase base, CreationCatalog c) {
  const step = CreationStep.classe;
  final b = base.build;
  final out = <CreationGrant>[];
  void add(GrantKind k, Iterable<String> ids, GrantSource s) => out.addAll([for (final id in ids) CreationGrant(k, id, s, step)]);
  // Le scelte salvate sono codici: il tipo si legge dal prefisso della voce.
  void codes(Iterable<String> ids, GrantSource s) {
    add(GrantKind.skill, ids.where((x) => x.startsWith('ABL')), s);
    add(GrantKind.tool, ids.where((x) => x.startsWith('TLS')), s);
    add(GrantKind.language, ids.where((x) => x.startsWith('LNG')), s);
  }

  if (c.entry(b.background?.id, 'background') case final bg?) {
    final tools = backgroundToolChoice(bg);
    codes([...backgroundSkills(bg), if (tools.length == 1) tools.single, ?b.background!.tool], GrantSource.background);
  }
  codes(b.languages, GrantSource.lingue);
  codes([?b.species?.skill], GrantSource.specie);
  for (final k in sheetClasses(base, c)) {
    codes([...k.pick.skills, for (final t in ((c.byId[k.pick.id]!.data['tools'] as Map?)?['ids'] as List?) ?? const []) '$t'], GrantSource.classe);
    codes([
      for (final g in k.grants) ...g.languages,
      for (final x in [...k.choices, ...k.subclassChoices]) if (x.choice.pick != 'expertise') ...x.picks,
    ], GrantSource.privilegio);
  }
  for (final f in b.feats) {
    add(GrantKind.feat, [f.id], GrantSource.talento);
    add(GrantKind.spellList, f.choices['spellList'] ?? const [], GrantSource.talento);
    codes(f.choices['proficiencies'] ?? const [], GrantSource.talento);
  }
  for (final s in sheetSpells(base, c).all) {
    // Solo scritto nel libro: non è ancora pronto, si può preparare.
    if (s.state == SpellState.book) continue;
    add(s.state == SpellState.cantrip ? GrantKind.cantrip : GrantKind.spell, [s.id], _source(s.sources.first.origin));
  }
  return out;
}

/// Abilità con competenza e abilità con Maestria.
({Set<String> trained, Set<String> expert}) ownedSkills(CharacterBase base, CreationCatalog c) {
  final all = sheetSkills(base, c).skills;
  return (
    trained: {for (final s in all) if (s.proficient) s.of.code},
    expert: {for (final s in all) if (s.expertise) s.of.code},
  );
}

/// Trucchetti fra [ids] che infliggono danni; [attack] = con un tiro per colpire (REG147). Dai dati
/// di tiro degli incantesimi (voci "spell_action").
List<String> damageCantrips(CreationCatalog c, Iterable<String> ids, {bool attack = false}) => [
      for (final id in ids)
        if (c.ofType(spellActionType).any((a) =>
            a.data['spell'] == id &&
            (!attack || a.data['attack'] != null) &&
            ((a.data['rolls'] as List?) ?? const []).any((r) => r is Map && r['kind'] == 'damage')))
          id,
    ];

/// Tipi di trucchetto posseduti, per i prerequisiti delle suppliche (REG147).
Set<String> ownedCantripKinds(CreationCatalog c, Iterable<String> ids) => {
      if (damageCantrips(c, ids).isNotEmpty) 'damage',
      if (damageCantrips(c, ids, attack: true).isNotEmpty) 'attackDamage',
    };
