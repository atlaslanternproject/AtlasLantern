// REG047 — Forza richiesta da un'armatura (cartella: equipaggiamento).
// Regola: se l'armatura indica un punteggio di Forza, chi la indossa ha la velocità ridotta
//   di 10 piedi (3 m) a meno che la sua Forza sia uguale o superiore a quel punteggio.
// Fonte: SRD 5.2.1 p. 92 (inglese), "Strength".
// Esempio: Armatura a piastre (For 15) con Forza 14 → velocità −10 piedi; con 15 → nessuna riduzione.
// Test: test/rules/equipaggiamento/reg047_forza_armatura_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg047Info =
    RuleInfo(code: 'REG047', folder: 'equipaggiamento', file: 'reg047_forza_armatura', srdPage: 92);

/// Riduzione della velocità, in piedi.
const int armorSpeedPenaltyFt = 10;

/// Piedi di velocità persi. [strengthMin] null = l'armatura non chiede Forza.
int armorSpeedPenalty({required int strScore, int? strengthMin}) =>
    strengthMin != null && strScore < strengthMin ? armorSpeedPenaltyFt : 0;
