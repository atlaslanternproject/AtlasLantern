// REG030 — Peso delle monete (cartella: monete).
// Regola: 50 monete pesano 1 libbra (0,5 kg). Il peso si calcola sempre, ma conta nel carico solo
//   se il DM lo attiva nella campagna (spento di base).
// Fonte: SRD 5.2.1 p. 90 (inglese).
// Esempio: 150 monete → 3 libbre (1,5 kg).
// Test: test/rules/monete/reg030_peso_monete_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'mon.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg030Info = RuleInfo(code: 'REG030', folder: 'monete', file: 'reg030_peso_monete', srdPage: 90);

/// Monete per una libbra.
const int coinsPerPound = 50;

/// Peso in libbre di un numero di monete (qualunque tipo).
double coinWeightLb(int coins) => coins / coinsPerPound;

/// Peso delle monete che conta nel carico: 0 se il DM non l'ha attivato.
double coinLoadLb(Map<Coin, int> purse, {required bool dmCountsCoins}) =>
    dmCountsCoins ? coinWeightLb(purse.values.fold<int>(0, (a, b) => a + b)) : 0;
