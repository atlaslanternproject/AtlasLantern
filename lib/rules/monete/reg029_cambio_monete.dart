// REG029 — Cambio monete (cartella: monete).
// Regola: 1 mo = 100 mr = 10 ma = 2 me; 1 mp = 10 mo. La conversione si mostra sempre (es. "= 12,5
//   mo"); il cambio vero si fa solo su richiesta ("Cambia in MO", con conferma): tutto diventa mo,
//   il resto in ma e mr.
// Fonte: SRD 5.2.1 p. 90 (inglese).
// Esempio: 3 mp + 5 ma + 7 mr → 3.057 mr = 30,57 mo; cambiate: 30 mo, 5 ma, 7 mr.
// Test: test/rules/monete/reg029_cambio_monete_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'mon.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg029Info = RuleInfo(code: 'REG029', folder: 'monete', file: 'reg029_cambio_monete', srdPage: 90);

/// Valore totale in monete di rame.
int totalCp(Map<Coin, int> purse) =>
    purse.entries.fold<int>(0, (sum, e) => sum + e.key.valueCp * e.value);

/// Valore espresso in un'altra moneta (es. mo): solo da mostrare, non cambia la borsa.
double valueIn(Coin coin, int cp) => cp / coin.valueCp;

/// "Cambia in MO": tutto in monete d'oro, il resto in argento e rame (stesso valore).
Map<Coin, int> exchangeToGold(Map<Coin, int> purse) {
  final cp = totalCp(purse);
  final gold = cp ~/ Coin.gp.valueCp;
  final rest = cp % Coin.gp.valueCp;
  return {
    Coin.gp: gold,
    Coin.sp: rest ~/ Coin.sp.valueCp,
    Coin.cp: rest % Coin.sp.valueCp,
  };
}
