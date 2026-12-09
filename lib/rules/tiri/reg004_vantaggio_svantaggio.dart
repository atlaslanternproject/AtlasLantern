// REG004 — Vantaggio e svantaggio (cartella: tiri).
// Regola: vantaggio = due d20, si tiene il più alto; svantaggio = il più basso; più fonti dello
//   stesso tipo non si sommano; vantaggio e svantaggio insieme si annullano.
// Fonte: SRD 5.2.1 p. 177 (inglese).
// Esempio: 3 fonti di vantaggio + 1 di svantaggio → tiro normale.
// Test: test/rules/tiri/reg004_vantaggio_svantaggio_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg004Info = RuleInfo(code: 'REG004', folder: 'tiri', file: 'reg004_vantaggio_svantaggio', srdPage: 177);

enum RollMode { normal, advantage, disadvantage }

/// Modalità finale dalle fonti di vantaggio e svantaggio.
RollMode resolveRollMode({required int advantageSources, required int disadvantageSources}) {
  final adv = advantageSources > 0;
  final dis = disadvantageSources > 0;
  if (adv == dis) return RollMode.normal; // nessuna, o si annullano
  return adv ? RollMode.advantage : RollMode.disadvantage;
}

/// Quanti d20 si tirano.
int d20Count(RollMode mode) => mode == RollMode.normal ? 1 : 2;
