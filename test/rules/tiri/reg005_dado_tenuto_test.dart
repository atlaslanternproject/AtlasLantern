// REG005 — Dado tenuto con vantaggio o svantaggio: lib/rules/tiri/reg005_dado_tenuto.dart.
// Esempio della regola: vantaggio [4, 17] → 17 · svantaggio [4, 17] → 4.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG005: Dado tenuto con vantaggio o svantaggio', () {
    expect(keptD20(RollMode.advantage, [4, 17]), 17);
    expect(keptD20(RollMode.disadvantage, [4, 17]), 4);
  });
}
