// REG006 — Ispirazione eroica (cartella: tiri).
// Regola: si ritira UN dado subito dopo il tiro e si usa il nuovo risultato, anche se peggiore; con
//   vantaggio o svantaggio si ritira uno solo dei due.
// Fonte: SRD 5.2.1 p. 9 (inglese).
// Esempio: [4, 17] ritirando il secondo con 2 → [4, 2].
// Test: test/rules/tiri/reg006_ispirazione_eroica_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg006Info = RuleInfo(code: 'REG006', folder: 'tiri', file: 'reg006_ispirazione_eroica', srdPage: 9);

/// Ispirazione eroica: sostituisce il dado in posizione [index] con [reroll]
/// (il nuovo risultato si usa comunque, anche se è peggiore).
List<int> heroicReroll(List<int> dice, int index, int reroll) =>
    [for (var i = 0; i < dice.length; i++) i == index ? reroll : dice[i]];
