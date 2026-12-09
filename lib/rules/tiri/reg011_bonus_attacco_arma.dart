// REG011 — Bonus di attacco con un'arma (cartella: tiri).
// Regola: modificatore (Forza in mischia, Destrezza a distanza o con arma accurata) + competenza se
//   competente con l'arma.
// Fonte: SRD 5.2.1 p. 178 (inglese).
// Esempio: Destrezza +2, competente, livello 1 → +4.
// Test: test/rules/tiri/reg011_bonus_attacco_arma_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import 'reg010_bonus_tiro_salvezza.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg011Info = RuleInfo(code: 'REG011', folder: 'tiri', file: 'reg011_bonus_attacco_arma', srdPage: 178);

/// Attacco con un'arma (stessa somma del tiro salvezza: mod. + competenza + bonus).
Explained<int> weaponAttackBonus({
  required int abilityMod,
  required bool proficient,
  required int proficiency,
  int bonus = 0,
}) => savingThrowBonus(
  abilityMod: abilityMod,
  proficient: proficient,
  proficiency: proficiency,
  bonus: bonus,
);
