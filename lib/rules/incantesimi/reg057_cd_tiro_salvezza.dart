// REG057 — CD del tiro salvezza degli incantesimi (cartella: incantesimi).
// Regola: CD = 8 + modificatore della caratteristica da incantatore + bonus di competenza
//   (spostata da ability.dart il 09/12/2026, REG dal 24/12/2026).
// Fonte: SRD 5.2.1 p. 106 (inglese), "Saving Throws".
// Esempio: Carisma +4, competenza +3 → CD 15.
// Test: test/rules/incantesimi/reg057_cd_tiro_salvezza_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg057Info = RuleInfo(code: 'REG057', folder: 'incantesimi', file: 'reg057_cd_tiro_salvezza', srdPage: 106);

/// CD del tiro salvezza di un incantesimo: 8 + mod. + competenza.
int saveDc({required int abilityMod, required int proficiency}) => 8 + abilityMod + proficiency;
