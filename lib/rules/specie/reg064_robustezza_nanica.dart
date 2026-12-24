// REG064 — Robustezza nanica (cartella: specie).
// Regola: i punti ferita massimi del Nano aumentano di 1, e di 1 ancora a ogni livello
//   guadagnato: in tutto +1 per livello del personaggio.
// Fonte: SRD 5.2.1 p. 84 (inglese), Dwarf → Dwarven Toughness.
// Esempio: Nano di 5º livello → +5 ai punti ferita massimi; un Elfo → +0.
// Dati: tratti con hpPerLevel (species_data.dart).
// Test: test/rules/specie/reg064_robustezza_nanica_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'species_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg064Info = RuleInfo(code: 'REG064', folder: 'specie', file: 'reg064_robustezza_nanica', srdPage: 84);

/// Punti ferita massimi in più dati dalla specie al livello [level].
int speciesHpBonus(SpeciesData s, int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return s.traits.fold(0, (sum, t) => sum + ((t.raw['hpPerLevel'] as num?)?.toInt() ?? 0) * level);
}
