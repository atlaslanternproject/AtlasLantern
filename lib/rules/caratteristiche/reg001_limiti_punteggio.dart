// REG001 — Limiti del punteggio di caratteristica (cartella: caratteristiche).
// Regola: Un punteggio va da 1 a 30 (di solito 1–20 per un avventuriero).
// Fonte: SRD 5.2.1 p. 6 (inglese).
// Esempio: 10 è valido; 0 e 31 no.
// Test: test/rules/caratteristiche/reg001_limiti_punteggio_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg001Info = RuleInfo(code: 'REG001', folder: 'caratteristiche', file: 'reg001_limiti_punteggio', srdPage: 6);

/// Punteggi ammessi dalle regole (1–30).
const int minAbilityScore = 1;
const int maxAbilityScore = 30;

/// Il punteggio è dentro i limiti?
bool isValidAbilityScore(int score) => score >= minAbilityScore && score <= maxAbilityScore;
