// REG090 — Attacchi a distanza in mischia (SRD 5.2.1 p. 15).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(rangedInMeleeDisadvantage(enemyWithin5ft: true), isTrue);
    expect(rangedInMeleeDisadvantage(enemyWithin5ft: true, enemyIncapacitated: true), isFalse);
    expect(rangedInMeleeDisadvantage(enemyWithin5ft: true, enemySeesYou: false), isFalse);
    expect(rangedInMeleeDisadvantage(enemyWithin5ft: false), isFalse);
  });
}
