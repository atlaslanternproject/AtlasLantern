// REG097 — Terreno difficile (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(movementCost(5, difficult: true), 10);
    expect(movementCost(5), 5);
    expect(movementCost(5, difficult: true, slowMode: true), 15);
  });
}
