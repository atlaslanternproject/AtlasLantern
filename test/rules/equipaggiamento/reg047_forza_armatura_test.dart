// REG047 — Forza richiesta: lib/rules/equipaggiamento/reg047_forza_armatura.dart.
// Esempio della regola: Armatura a piastre (For 15), Forza 14 → −10 piedi; 15 → 0.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG047: velocità −10 piedi sotto la Forza richiesta', () {
    expect(armorSpeedPenalty(strScore: 14, strengthMin: 15), 10);
    expect(armorSpeedPenalty(strScore: 15, strengthMin: 15), 0);
    expect(armorSpeedPenalty(strScore: 8), 0);
  });
}
