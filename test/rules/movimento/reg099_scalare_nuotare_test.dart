// REG099 — Scalare e nuotare (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(climbSwimCost(10), 20);
    expect(climbSwimCost(10, hasSpeed: true), 10);
    expect(climbSwimCost(10, difficult: true), 30);
    expect(climbSwimDc, 15);
  });
}
