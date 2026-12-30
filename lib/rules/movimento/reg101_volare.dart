// REG101 — Volare e fluttuare (cartella: movimento).
// Regola: con una Velocità di volare resti in aria finché atterri, cadi o muori. Mentre voli cadi se hai la condizione Incapacitato o Prono o se la Velocità di volare arriva a 0, a meno che tu possa fluttuare. Caduta: REG113.
// Fonte: SRD 5.2.1 p. 182 (inglese).
// Esempio: Incapacitato in volo → cadi; se fluttui → resti in aria.
// Test: test/rules/movimento/reg101_volare_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg101Info = RuleInfo(code: 'REG101', folder: 'movimento', file: 'reg101_volare', srdPage: 182);

/// Una creatura in volo cade? Sì se Incapacitata, Prona o con Velocità di volare 0, salvo che fluttui.
bool fallsWhileFlying({bool incapacitated = false, bool prone = false, int flySpeedFt = 1, bool canHover = false}) =>
    !canHover && (incapacitated || prone || flySpeedFt <= 0);
