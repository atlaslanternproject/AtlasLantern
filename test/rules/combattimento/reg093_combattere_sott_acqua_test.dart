// REG093 — Combattere sott'acqua (SRD 5.2.1 p. 16).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(underwaterMelee(hasSwimSpeed: false, piercing: false), UnderwaterAttack.disadvantage);
    expect(underwaterMelee(hasSwimSpeed: false, piercing: true), UnderwaterAttack.normal);
    expect(underwaterMelee(hasSwimSpeed: true, piercing: false), UnderwaterAttack.normal);
    expect(underwaterRanged(distanceFt: 90, normalRangeFt: 80), UnderwaterAttack.autoMiss);
    expect(underwaterRanged(distanceFt: 30, normalRangeFt: 80), UnderwaterAttack.disadvantage);
  });
}
