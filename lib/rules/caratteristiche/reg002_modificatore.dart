// REG002 — Modificatore di caratteristica (cartella: caratteristiche).
// Regola: modificatore = (punteggio − 10) / 2, per difetto.
// Fonte: SRD 5.2.1 p. 6 (inglese).
// Esempio: 8 → −1 · 10 → 0 · 15 → +2 · 20 → +5 · 30 → +10.
// Test: test/rules/caratteristiche/reg002_modificatore_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg001_limiti_punteggio.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg002Info = RuleInfo(code: 'REG002', folder: 'caratteristiche', file: 'reg002_modificatore', srdPage: 6);

/// Modificatore: 8 → −1, 10 → 0, 15 → +2, 20 → +5, 30 → +10.
int abilityModifier(int score) {
  if (!isValidAbilityScore(score)) {
    throw RangeError.range(score, minAbilityScore, maxAbilityScore, 'score');
  }
  return ((score - 10) / 2).floor();
}
