// REG113 — Caduta (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dadi, acqua, prono', () {
    expect(fallDamageDice(50), 5);
    expect(fallDamageDice(9), 0);
    expect(fallDamageDice(500), 20);
    expect(fallDamage(17, liquidCheckSucceeded: true), 8);
    expect(proneAfterFall(0), isFalse);
    expect(fallIntoWaterDc, 15);
  });
}
