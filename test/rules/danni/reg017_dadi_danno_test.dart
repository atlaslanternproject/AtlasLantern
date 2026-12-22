// REG017 — Dadi di danno e colpo critico: lib/rules/danni/reg017_dadi_danno.dart.
// Esempio della regola: 2d6 + 3 con dadi 4 e 5 → 12; critico: 4 dadi + 3.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG017: Dadi di danno e colpo critico', () {
    final d = DamageDice.parse('2d6+3', Dmg.fire)!;
    expect(d.total([4, 5]).value, 12);
    expect(d.diceToRoll(critical: true), 4);
    expect(d.total([1, 1, 1, 1], critical: true).value, 7);
  });
}
