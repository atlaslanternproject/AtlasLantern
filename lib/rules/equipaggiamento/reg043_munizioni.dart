// REG043 — Munizioni e recupero (cartella: equipaggiamento).
// Regola: con un'arma con la proprietà munizioni si attacca a distanza solo se si hanno
//   munizioni; ogni attacco ne consuma una. Dopo un combattimento si può spendere 1 minuto
//   per recuperare metà delle munizioni usate, arrotondando per difetto; le altre sono perse.
// Fonte: SRD 5.2.1 p. 89 (inglese), "Ammunition" (regola 2024; il recupero era rimandato da F5).
// Esempio: 20 frecce, 7 tiri → ne restano 13; dopo 1 minuto se ne recuperano 3 → 16.
// Test: test/rules/equipaggiamento/reg043_munizioni_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg043Info =
    RuleInfo(code: 'REG043', folder: 'equipaggiamento', file: 'reg043_munizioni', srdPage: 89);

/// Minuti da spendere dopo il combattimento per il recupero.
const int ammunitionRecoveryMinutes = 1;

/// Si può tirare solo con almeno una munizione.
bool canFire(int ammunitionLeft) => ammunitionLeft > 0;

/// Munizioni dopo [attacks] attacchi (mai sotto zero: senza munizioni non si tira).
int ammunitionAfter(int ammunitionLeft, int attacks) => (ammunitionLeft - attacks).clamp(0, ammunitionLeft);

/// Munizioni recuperate dopo il combattimento: metà di quelle usate, per difetto.
int ammunitionRecovered(int used) => used <= 0 ? 0 : used ~/ 2;
