// REG018 — Resistenza, vulnerabilità, immunità (cartella: danni).
// Regola: resistenza = metà per difetto; vulnerabilità = doppio; immunità = nessun danno; ciascuna
//   una volta sola. Ordine: altre modifiche, poi resistenza, poi vulnerabilità.
// Fonte: SRD 5.2.1 p. 188 (inglese).
// Esempio: 7 danni da fuoco con resistenza al fuoco → 3.
// Test: test/rules/danni/reg018_resistenze_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import 'dmg.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg018Info = RuleInfo(code: 'REG018', folder: 'danni', file: 'reg018_resistenze', srdPage: 188);

class DamageDefenses {
  const DamageDefenses({
    this.resistances = const {},
    this.vulnerabilities = const {},
    this.immunities = const {},
  });

  final Set<Dmg> resistances;
  final Set<Dmg> vulnerabilities;
  final Set<Dmg> immunities;
}

/// Danno finale spiegato per una parte di un solo tipo.
Explained<int> applyDefenses(int damage, Dmg type, DamageDefenses d, {int flatAdjustment = 0}) {
  if (d.immunities.contains(type)) {
    return Explained(0, [ExplainStep('damage', damage), ExplainStep('immunity', -damage)]);
  }
  final steps = [ExplainStep('damage', damage)];
  var value = damage;
  if (flatAdjustment != 0) {
    final after = (value + flatAdjustment) < 0 ? 0 : value + flatAdjustment;
    steps.add(ExplainStep('adjustment', after - value));
    value = after;
  }
  if (d.resistances.contains(type)) {
    final half = value ~/ 2;
    steps.add(ExplainStep('resistance', half - value));
    value = half;
  }
  if (d.vulnerabilities.contains(type)) {
    steps.add(ExplainStep('vulnerability', value));
    value *= 2;
  }
  return Explained(value, steps);
}
