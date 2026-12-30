// REG142 — Trascrivere pergamene magiche (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tabella', () {
    expect(spellScrollCost(0), (1, 1500));
    expect(spellScrollCost(3), (5, 15000));
    expect(spellScrollCost(9), (120, 5000000));
    expect(spellScrollCost(10), isNull);
    expect(spellScrollCost(-1), isNull);
  });
  test('prerequisiti', () {
    expect(canScribeScroll(arcana: true, calligrapher: false, spellPrepared: true), isTrue);
    expect(canScribeScroll(arcana: false, calligrapher: true, spellPrepared: true), isTrue);
    expect(canScribeScroll(arcana: true, calligrapher: true, spellPrepared: false), isFalse);
    expect(canScribeScroll(arcana: false, calligrapher: false, spellPrepared: true), isFalse);
  });
}
