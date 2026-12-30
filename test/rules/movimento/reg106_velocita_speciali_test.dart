// REG106 — Velocità speciali (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    // Esempio SRD: Velocità 30, volare 40 → vola 10, cammina 10 (30-10 = 20 a piedi), vola 40-20 = 20.
    expect(remainingAfterSwitch(30, 10), 20);
    expect(remainingAfterSwitch(40, 20), 20);
    expect(remainingAfterSwitch(30, 40), 0);
  });
}
