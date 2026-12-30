// REG098 — Strisciare (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(crawlCost(10), 20);
    expect(crawlCost(10, difficult: true), 30);
    expect(standUpCost(30), 15);
    expect(standUpCost(0), isNull);
  });
}
