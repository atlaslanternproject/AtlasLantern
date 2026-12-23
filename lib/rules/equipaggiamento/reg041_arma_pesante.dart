// REG041 — Arma pesante (cartella: equipaggiamento).
// Regola: svantaggio ai tiri per colpire con un'arma pesante se è da mischia e la Forza è
//   inferiore a 13, o se è a distanza e la Destrezza è inferiore a 13 (punteggi, non
//   modificatori).
// Fonte: SRD 5.2.1 p. 89 (inglese), "Heavy".
// Esempio: Spadone con Forza 12 → svantaggio; con Forza 13 → tiro normale.
// Test: test/rules/equipaggiamento/reg041_arma_pesante_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg041Info =
    RuleInfo(code: 'REG041', folder: 'equipaggiamento', file: 'reg041_arma_pesante', srdPage: 89);

/// Punteggio minimo per un'arma pesante senza svantaggio.
const int heavyWeaponMinScore = 13;

/// true = svantaggio al tiro per colpire.
bool heavyWeaponDisadvantage({required bool melee, required int strScore, required int dexScore}) =>
    (melee ? strScore : dexScore) < heavyWeaponMinScore;
