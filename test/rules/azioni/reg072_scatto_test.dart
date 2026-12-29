// REG072 — Scatto: movimento in più pari alla Velocità modificata (SRD 5.2.1 p. 180).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi del testo SRD', () {
    expect(dashMovement(30).value, 60);
    expect(dashMovement(15).value, 30);
    expect(dashMovement(30, dashes: 2).value, 90);
    expect(dashMovement(0).value, 0);
    expect(formula(dashMovement(30)), '30 + 30 = 60');
  });
}
