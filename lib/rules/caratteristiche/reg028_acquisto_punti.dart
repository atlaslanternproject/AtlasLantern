// REG028 — Acquisto a punti (cartella: caratteristiche).
// Regola: 27 punti; ogni punteggio da 8 a 15 costa: 8→0, 9→1, 10→2, 11→3, 12→4, 13→5, 14→7, 15→9.
// Fonte: SRD 5.2.1 p. 22 (inglese).
// Esempio: 15, 15, 15, 8, 8, 8 → 27 punti (validi); un 14 costa 7.
// Test: test/rules/caratteristiche/reg028_acquisto_punti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'ast.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg028Info = RuleInfo(code: 'REG028', folder: 'caratteristiche', file: 'reg028_acquisto_punti', srdPage: 22);

/// Punti a disposizione.
const int pointBuyBudget = 27;

/// Costo di ogni punteggio (tabella "Ability Score Point Costs").
const Map<int, int> pointBuyCosts = {8: 0, 9: 1, 10: 2, 11: 3, 12: 4, 13: 5, 14: 7, 15: 9};

/// Punti spesi; RangeError se un punteggio è fuori da 8–15.
int pointBuyCost(Map<Ast, int> scores) {
  var total = 0;
  for (final MapEntry(:key, :value) in scores.entries) {
    final cost = pointBuyCosts[value];
    if (cost == null) throw RangeError('${key.code}: $value non si compra (solo 8–15)');
    total += cost;
  }
  return total;
}

/// Punti che restano (negativo = troppi spesi).
int pointBuyLeft(Map<Ast, int> scores) => pointBuyBudget - pointBuyCost(scores);

/// Tutte e sei le caratteristiche, valori 8–15, al massimo 27 punti.
bool isValidPointBuy(Map<Ast, int> scores) =>
    scores.length == Ast.values.length &&
    scores.values.every(pointBuyCosts.containsKey) &&
    pointBuyLeft(scores) >= 0;
