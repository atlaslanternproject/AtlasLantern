// REG058 — Concentrazione: CD dopo aver subito danni (cartella: incantesimi).
// Regola: tiro salvezza su Costituzione; CD = 10 o metà dei danni subiti (per difetto),
//   il numero più alto, fino a una CD massima di 30 (spostata da hit_points.dart il
//   09/12/2026, REG dal 24/12/2026).
// Fonte: SRD 5.2.1 p. 179 (inglese), glossario "Concentration" > "Damage".
// Esempio: 25 danni → CD 12; 5 danni → CD 10; 100 danni → CD 30 (non 50).
// Test: test/rules/incantesimi/reg058_concentrazione_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg058Info = RuleInfo(code: 'REG058', folder: 'incantesimi', file: 'reg058_concentrazione', srdPage: 179);

/// CD massima del tiro salvezza per la concentrazione.
const int maxConcentrationDc = 30;

/// CD del tiro salvezza per mantenere la concentrazione dopo [damage] danni.
int concentrationDc(int damage) {
  final half = damage ~/ 2;
  final dc = half > 10 ? half : 10;
  return dc > maxConcentrationDc ? maxConcentrationDc : dc;
}
