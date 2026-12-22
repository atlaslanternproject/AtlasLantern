// REG034 — Consumabili (cartella: oggetti).
// Regola: pozioni, frecce, razioni…: la quantità scende quando li usi (con conferma), e si può
//   annullare l'ultimo uso.
// Fonte: SRD 5.2.1 p. 94 (inglese).
// Esempio: 20 frecce, un colpo → 19; Annulla → 20.
// Test: test/rules/oggetti/reg034_consumabili_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg034Info = RuleInfo(code: 'REG034', folder: 'oggetti', file: 'reg034_consumabili', srdPage: 94);

class Consumable {
  const Consumable(this.quantity) : assert(quantity >= 0);

  final int quantity;

  bool get isEmpty => quantity == 0;

  /// Usa [n] pezzi; StateError se non bastano. Per annullare basta tenere il valore di prima.
  Consumable use([int n = 1]) {
    if (n > quantity) throw StateError('ne restano $quantity, servono $n');
    return Consumable(quantity - n);
  }
}
