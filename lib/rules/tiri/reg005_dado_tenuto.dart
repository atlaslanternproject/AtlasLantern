// REG005 — Dado tenuto con vantaggio o svantaggio (cartella: tiri).
// Regola: con vantaggio si tiene il d20 più alto, con svantaggio il più basso; tutti i dadi si
//   mostrano.
// Fonte: SRD 5.2.1 p. 177 (inglese).
// Esempio: vantaggio [4, 17] → 17 · svantaggio [4, 17] → 4.
// Test: test/rules/tiri/reg005_dado_tenuto_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg004_vantaggio_svantaggio.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg005Info = RuleInfo(code: 'REG005', folder: 'tiri', file: 'reg005_dado_tenuto', srdPage: 177);

/// Dado tenuto tra quelli tirati (tutti vanno mostrati a schermo).
int keptD20(RollMode mode, List<int> dice) {
  if (dice.isEmpty) throw ArgumentError('nessun dado');
  if (dice.length == 1 || mode == RollMode.normal) return dice.first;
  final a = dice[0], b = dice[1];
  return mode == RollMode.advantage ? (a > b ? a : b) : (a < b ? a : b);
}
