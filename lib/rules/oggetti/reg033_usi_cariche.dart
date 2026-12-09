// REG033 — Usi e cariche (cartella: oggetti).
// Regola: un uso scala una carica (con conferma nell'interfaccia); le cariche tornano al momento
//   indicato dall'oggetto: riposo breve (anche con il lungo), riposo lungo, alba.
// Fonte: SRD 5.2.1 p. 207 (inglese).
// Esempio: 3 cariche su 3, un uso → 2; all'alba tornano 3 se l'oggetto si ricarica all'alba.
// Test: test/rules/oggetti/reg033_usi_cariche_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg033Info = RuleInfo(code: 'REG033', folder: 'oggetti', file: 'reg033_usi_cariche', srdPage: 207);

/// Quando si ricaricano gli usi di un oggetto.
enum Recharge { none, shortRest, longRest, dawn }

/// Evento che può ricaricare.
enum RechargeEvent { shortRest, longRest, dawn }

class Charges {
  const Charges({required this.current, required this.max, this.recharge = Recharge.none})
      : assert(current >= 0 && current <= max);

  final int current;
  final int max;
  final Recharge recharge;

  /// Usa [n] cariche; StateError se non bastano.
  Charges spend([int n = 1]) {
    if (n > current) throw StateError('cariche insufficienti: $current, servono $n');
    return Charges(current: current - n, max: max, recharge: recharge);
  }

  /// Dopo [event]: piene se l'oggetto si ricarica così (il riposo lungo ricarica anche
  /// quelli "riposo breve").
  Charges after(RechargeEvent event) {
    final full = switch (recharge) {
      Recharge.shortRest => event == RechargeEvent.shortRest || event == RechargeEvent.longRest,
      Recharge.longRest => event == RechargeEvent.longRest,
      Recharge.dawn => event == RechargeEvent.dawn,
      Recharge.none => false,
    };
    return full ? Charges(current: max, max: max, recharge: recharge) : this;
  }
}
