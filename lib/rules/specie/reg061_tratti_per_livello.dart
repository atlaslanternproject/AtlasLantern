// REG061 — Tratti e incantesimi della specie per livello (cartella: specie).
// Regola: il personaggio ottiene tutti i tratti della specie; alcuni arrivano a un livello del
//   personaggio (Volo draconico e Forma Grande al 5º). Lignaggi elfici e retaggi immondi: il
//   beneficio di 1º livello subito, poi un incantesimo al 3º e uno al 5º livello, sempre
//   preparati. La caratteristica da incantatore (Intelligenza, Saggezza o Carisma) si sceglie
//   insieme al lignaggio o al retaggio.
// Fonte: SRD 5.2.1 pp. 84-86 (inglese), Elven Lineage, Gnomish Lineage, Fiendish Legacy.
// Esempio: Drow al 4º livello → luci danzanti e luminescenza; al 5º anche oscurità.
// Dati: traits[].level, traits[].spells e options[].spells (species_data.dart).
// Test: test/rules/specie/reg061_tratti_per_livello_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'species_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg061Info = RuleInfo(code: 'REG061', folder: 'specie', file: 'reg061_tratti_per_livello', srdPage: 84);

/// Tratti attivi al livello [level] del personaggio (1–20).
List<SpeciesTrait> speciesTraitsAt(SpeciesData s, int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return [for (final t in s.traits) if (t.level <= level) t];
}

/// Tratti che arrivano più avanti (per mostrare "dal 5º livello").
List<SpeciesTrait> speciesLaterTraits(SpeciesData s) => [for (final t in s.traits) if (t.level > 1) t];

/// Incantesimi della specie al livello [level]: quelli dei tratti e dell'opzione scelta
/// ([option], es. "drow"), in ordine di livello. Senza opzione solo quelli dei tratti.
List<String> speciesSpellsAt(SpeciesData s, int level, {String? option}) {
  List<String> upTo(Map<int, List<String>> m) => [
        for (final k in (m.keys.toList()..sort()))
          if (k <= level) ...m[k]!,
      ];
  return [
    for (final t in speciesTraitsAt(s, level)) ...upTo(t.spells),
    ...upTo(s.option(option)?.spells ?? const {}),
  ];
}

/// La caratteristica da incantatore scelta è ammessa? (AST004–006 nell'SRD).
bool speciesSpellAbilityAllowed(SpeciesData s, String ability) => s.spellAbility.contains(ability);
