// REG021 — Riposo breve (Dadi Vita): lib/rules/riposo/reg021_riposo_breve.dart.
// Esempio della regola: Dado Vita 1 con Costituzione −1 → cura 1 (minimo).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG021: Riposo breve (Dadi Vita)', () {
    expect(hitDieHealing(1, -1), 1);
    final s = const RestState(hp: HitPoints(current: 5, max: 20), hitDiceLeft: 2, hitDiceMax: 3).shortRest([6], 2);
    expect([s.hp.current, s.hitDiceLeft], [13, 1]);
  });
}
