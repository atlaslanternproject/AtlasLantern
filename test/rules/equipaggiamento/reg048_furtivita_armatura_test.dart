// REG048 — Armatura e Furtività: lib/rules/equipaggiamento/reg048_furtivita_armatura.dart.
// Esempio della regola: Corazza a scaglie → svantaggio; Giaco di maglia → normale.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG048: svantaggio a Furtività, unito alle altre fonti', () {
    expect(armorStealthMode(stealthDisadvantage: true), RollMode.disadvantage);
    expect(armorStealthMode(stealthDisadvantage: false), RollMode.normal);
    // con un vantaggio da un'altra fonte si annulla (REG004)
    expect(
        resolveRollMode(
            advantageSources: 1, disadvantageSources: armorStealthDisadvantageSources(stealthDisadvantage: true)),
        RollMode.normal);
  });
}
