// REG123 — Effetti simultanei e arrotondamento (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('per difetto', () {
    expect(halfRoundDown(7), 3);
    expect(roundDownDiv(-3, 2), -2);
    expect(decidesSimultaneousOrder(isCurrentTurn: true), isTrue);
  });
}
