// CREAZIONE — PF, CA, Iniziativa e Velocità al 1° livello, dai dati della bozza (30/12/2026). Il
// calcolo e i passaggi spiegati sono UNICI con la scheda: characters/domain/numbers/
// character_numbers.dart; qui si preparano solo i dati: classe, specie, punteggi, talenti e le
// armature dei pacchetti scelti. Codici dei passaggi tradotti in creation_why.dart. Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import '../../characters/domain/numbers/character_numbers.dart';
import 'creation_choice.dart';
import 'creation_choices.dart';
import 'creation_equipment.dart';
import 'creation_view.dart';

CharacterNumbers creationNumbers(CreationView v) {
  final cls = v.classData, scores = v.scores;
  return characterNumbers(NumberFacts(
    classes: [if (cls != null) NumberClass(cls, grants: classGrantsNow(v.draft, cls))],
    level: creationLevel,
    species: v.speciesData,
    speciesId: v.species?.id,
    speciesOption: v.draft.speciesOption,
    scores: scores.length == Ast.values.length ? {for (final a in Ast.values) a: scores[a.code]!} : null,
    feats: [for (final g in v.grants) if (g.kind == GrantKind.feat) ?v.catalog.byId[g.id]],
    armor: [for (final l in startingLines(v) ?? const <EquipmentLine>[]) if (v.catalog.byId[l.id] case final e? when e.data['category'] == 'armor') e],
  ));
}

/// Categorie di armatura e scudo usate per la CA mostrata ('light', 'shield'…); vuoto = niente addosso.
Set<String> creationArmorKinds(CreationView v) => {
      for (final s in creationNumbers(v).ac?.steps ?? const <ExplainStep>[])
        if (v.catalog.byId[s.detail] case final CompendiumEntry e when e.data['category'] == 'armor') '${e.data['armorCategory']}',
    };

/// Voci dei due pacchetti scelti (null finché manca una scelta).
List<EquipmentLine>? startingLines(CreationView v) {
  final cls = v.cls, bg = v.background;
  if (cls == null || bg == null) return null;
  final a = classEquipmentLines(v.draft, cls, v.catalog), b = backgroundEquipmentLines(bg, v.draft.bgEquipment, v.draft.bgPicks, v.draft.bgTool);
  return a == null || b == null ? null : [...a, ...b];
}
