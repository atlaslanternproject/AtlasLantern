// REG095 — Sanguinante (cartella: combattimento).
// Regola: una creatura è Sanguinante quando ha metà dei suoi punti ferita o meno. Da solo non ha effetti, ma altri effetti possono dipenderne.
// Fonte: SRD 5.2.1 p. 178 (inglese).
// Esempio: PF massimi 25: 12 → Sanguinante; 13 → no.
// Test: test/rules/combattimento/reg095_sanguinante_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg095Info = RuleInfo(code: 'REG095', folder: 'combattimento', file: 'reg095_sanguinante', srdPage: 178);

/// Sanguinante: punti ferita attuali alla metà del massimo o meno.
bool isBloodied(int hp, int maxHp) => maxHp > 0 && hp * 2 <= maxHp;
