// REG002 — Modificatore di caratteristica: lib/rules/caratteristiche/reg002_modificatore.dart.
// Esempio della regola: 8 → −1 · 10 → 0 · 15 → +2 · 20 → +5 · 30 → +10.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG002: Modificatore di caratteristica', () {
    expect([8, 10, 15, 20, 30].map(abilityModifier), [-1, 0, 2, 5, 10]);
    expect(abilityModifier(1), -5);
    expect(() => abilityModifier(0), throwsRangeError);
  });
}
