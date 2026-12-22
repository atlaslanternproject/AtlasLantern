// REG003 — Bonus di competenza (cartella: caratteristiche).
// Regola: +2 ai livelli 1–4, poi +1 ogni 4 livelli fino a +6.
// Fonte: SRD 5.2.1 p. 7 (inglese).
// Esempio: livello 1 → +2 · 5 → +3 · 17 → +6.
// Test: test/rules/caratteristiche/reg003_bonus_competenza_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg003Info = RuleInfo(code: 'REG003', folder: 'caratteristiche', file: 'reg003_bonus_competenza', srdPage: 7);

/// Bonus di competenza per livello del personaggio (1–20):
/// 1–4 +2 · 5–8 +3 · 9–12 +4 · 13–16 +5 · 17–20 +6.
int proficiencyBonus(int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return 2 + (level - 1) ~/ 4;
}
