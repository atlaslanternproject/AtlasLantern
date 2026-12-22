// REG019 — Punti ferita: danni, cure, PF temporanei: lib/rules/punti_ferita/reg019_punti_ferita.dart.
// Esempio della regola: PF 10/20 con 5 temporanei, 8 danni → 7/20, temporanei 0.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG019: Punti ferita: danni, cure, PF temporanei', () {
    final r = const HitPoints(current: 10, max: 20, temp: 5).takeDamage(8);
    expect([r.hp.current, r.hp.temp, r.absorbedByTemp], [7, 0, 5]);
    expect(const HitPoints(current: 5, max: 10).takeDamage(15).instantDeath, isTrue);
    expect(const HitPoints(current: 18, max: 20).heal(5).current, 20);
  });
}
