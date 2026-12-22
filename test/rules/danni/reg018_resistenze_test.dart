// REG018 — Resistenza, vulnerabilità, immunità: lib/rules/danni/reg018_resistenze.dart.
// Esempio della regola: 7 danni da fuoco con resistenza al fuoco → 3.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG018: Resistenza, vulnerabilità, immunità', () {
    expect(applyDefenses(7, Dmg.fire, const DamageDefenses(resistances: {Dmg.fire})).value, 3);
    expect(applyDefenses(7, Dmg.fire, const DamageDefenses(vulnerabilities: {Dmg.fire})).value, 14);
    expect(applyDefenses(7, Dmg.fire, const DamageDefenses(immunities: {Dmg.fire})).value, 0);
  });
}
