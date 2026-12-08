// MOTORE DI BASE — resistenze, vulnerabilità, immunità (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, glossario "Resistance", "Vulnerability",
// "Immunity"): resistenza = metà per difetto; vulnerabilità = doppio; immunità =
// nessun danno; ciascuna si applica UNA volta sola anche con più fonti.
// Ordine: prima le altre modifiche (bonus, riduzioni), poi resistenza, poi
// vulnerabilità — DA VERIFICARE sul PDF SRD 5.2 ufficiale (non leggibile nella fonte
// usata; è l'ordine del Player's Handbook 2024). Esempio: 7 con resistenza = 3.
// Solo Dart puro.
import 'damage.dart';
import 'explain.dart';

class DamageDefenses {
  const DamageDefenses({
    this.resistances = const {},
    this.vulnerabilities = const {},
    this.immunities = const {},
  });

  final Set<DamageType> resistances;
  final Set<DamageType> vulnerabilities;
  final Set<DamageType> immunities;
}

/// Danno finale spiegato per una parte di un solo tipo.
Explained<int> applyDefenses(int damage, DamageType type, DamageDefenses d, {int flatAdjustment = 0}) {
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
