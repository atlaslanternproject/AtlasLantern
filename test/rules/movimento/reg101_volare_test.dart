// REG101 — Volare e fluttuare (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(fallsWhileFlying(incapacitated: true), isTrue);
    expect(fallsWhileFlying(incapacitated: true, canHover: true), isFalse);
    expect(fallsWhileFlying(flySpeedFt: 0), isTrue);
    expect(fallsWhileFlying(), isFalse);
  });
}
