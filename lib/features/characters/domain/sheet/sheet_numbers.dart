// SCHEDA — i numeri in testa alla scheda (30/12/2026): PF massimi, CA, Iniziativa e Velocità dal
// personaggio salvato e dal suo livello, con lo stesso calcolo della creazione
// (domain/numbers/character_numbers.dart), e la somma di ogni punteggio di caratteristica.
// - Armatura: l'inventario non dice cosa è indossato. Conta ciò che si ha ADDOSSO (non dentro un
//   contenitore) e dà la CA più alta, e il "Perché?" lo dice (DA-CONFERMARE 71).
// - [uncountedFeatures]: privilegi che cambierebbero un numero ma non sono ancora nei calcoli; la
//   scheda li nomina invece di tacere. Quando un calcolo li copre: toglierli da qui.
// Solo Dart puro.
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../character_scores.dart';
import '../numbers/character_numbers.dart';
import 'sheet_build.dart';
import 'sheet_casting.dart';

CharacterNumbers sheetNumbers(Character c, CreationCatalog catalog) {
  final b = c.base.build, classes = sheetClasses(c.base, catalog);
  // Se una classe non è visibile i PF e la CA sarebbero sbagliati: meglio nessun numero.
  final all = classes.length == b.classes.length;
  return characterNumbers(NumberFacts(
    classes: [if (all) for (final k in classes) NumberClass(k.data, level: k.level, hp: k.pick.hp, grants: k.grants)],
    level: sheetLevel(c.base) ?? 1,
    species: b.species == null ? null : catalog.speciesData(b.species!.id),
    speciesId: b.species?.id,
    speciesOption: b.species?.option,
    scores: finalAbilities(c.base),
    feats: sheetFeats(c.base, catalog),
    armor: [
      for (final i in c.play.items.values)
        if (i.containerId == null && i.personal == null)
          if (catalog.byId[i.ref] case final e? when e.data['category'] == 'armor') e,
    ],
  ));
}

/// Il punteggio finale di [a], passo per passo: partenza, background, talenti, limite di 20 e
/// correzione a mano. Il totale è sempre quello di finalAbilities.
Explained<int> abilityExplained(CharacterBase base, Ast a) {
  final b = base.build, total = finalAbilities(base)[a]!;
  final steps = [
    ExplainStep('scoreStart', base.abilities[a]!),
    if (b.background case final bg? when (bg.increase[a.code] ?? 0) != 0) ExplainStep('entry', bg.increase[a.code]!, detail: bg.id),
    for (final f in b.feats)
      if ((f.choices['abilities'] ?? const <String>[]).where((x) => x == a.code).length case final n when n > 0) ExplainStep('entry', n, detail: f.id),
  ];
  final rest = total - steps.fold<int>(0, (n, s) => n + s.value);
  final fixed = b.overrides.any((o) => o.path == abilityOverridePath(a));
  return Explained(total, [...steps, if (rest != 0) ExplainStep(fixed ? 'scoreFixed' : 'scoreMax', rest)]);
}

/// Privilegio → numeri che cambierebbe.
const Map<String, Set<String>> _uncounted = {
  'draconicResilience': {'hp', 'ac'},
  'fastMovement': {'speed'},
  'unarmoredMovement': {'speed'},
  'roving': {'speed'},
  'disciplinedSurvivor': {'save'},
  'slipperyMind': {'save'},
  'auraOfProtection': {'save'},
  'jackOfAllTrades': {'skill'},
  'primalChampion': {'hp', 'ac', 'ability', 'save', 'skill'},
  'bodyAndMind': {'ac', 'ability', 'save', 'skill', 'initiative'},
};

/// Nomi (per lingua) dei privilegi ottenuti che il numero [id] non conta ancora.
List<Map<String, String>> uncountedFeatures(CharacterBase base, CreationCatalog catalog, String id) => [
      for (final c in sheetClasses(base, catalog))
        for (final f in [...c.features, ...c.subclassFeatures])
          if (_uncounted[f.code]?.contains(id) ?? false) f.name,
    ];
