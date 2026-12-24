// REG056 — Modificatore di attacco con incantesimo (cartella: incantesimi).
// Regola: modificatore di attacco = modificatore della caratteristica da incantatore +
//   bonus di competenza (spostata da ability.dart il 09/12/2026, REG dal 24/12/2026).
// Fonte: SRD 5.2.1 p. 106 (inglese), "Attack Rolls".
// Esempio: Carisma +4, competenza +3 → +7.
// Test: test/rules/incantesimi/reg056_attacco_incantesimo_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg056Info = RuleInfo(code: 'REG056', folder: 'incantesimi', file: 'reg056_attacco_incantesimo', srdPage: 106);

/// Modificatore di attacco con incantesimi: mod. della caratteristica da incantatore + competenza.
int spellAttackBonus({required int abilityMod, required int proficiency}) => abilityMod + proficiency;
