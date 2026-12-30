// REG126 — Iniziare a livelli superiori (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PE e monete', () {
    expect(startingXp(10), 64000);
    expect(startingGoldWithRoll(3, 7), 0);
    expect(startingGoldWithRoll(10, 4), 600);
    expect(startingGoldWithRoll(12, 1), 5250);
    expect(startingGoldBonus(20).baseGp, 20000);
  });
}
