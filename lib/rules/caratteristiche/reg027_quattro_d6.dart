// REG027 — Tiro casuale: 4d6 tenendo i 3 più alti (cartella: caratteristiche).
// Regola: si tirano quattro d6 e si sommano i tre più alti; sei volte, un valore per
//   caratteristica.
// Fonte: SRD 5.2.1 p. 22 (inglese).
// Esempio: dadi 6, 3, 1, 5 → 6 + 5 + 3 = 14 (si scarta l'1).
// Test: test/rules/caratteristiche/reg027_quattro_d6_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg027Info = RuleInfo(code: 'REG027', folder: 'caratteristiche', file: 'reg027_quattro_d6', srdPage: 22);

/// Un punteggio casuale dai 4 d6 già tirati: somma dei 3 più alti. Il dado scartato
/// resta nei passaggi (valore 0, il numero in [ExplainStep.detail]).
Explained<int> fourD6DropLowest(List<int> dice) {
  if (dice.length != 4) throw ArgumentError('servono 4 dadi, arrivati ${dice.length}');
  for (final d in dice) {
    if (d < 1 || d > 6) throw RangeError.range(d, 1, 6, 'd6');
  }
  final sorted = [...dice]..sort((a, b) => b.compareTo(a));
  return Explained.sum([
    for (final d in sorted.take(3)) ExplainStep('die.d6', d),
    ExplainStep('dropped', 0, detail: '${sorted.last}'),
  ]);
}
