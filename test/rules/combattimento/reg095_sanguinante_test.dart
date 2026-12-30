// REG095 — Sanguinante (SRD 5.2.1 p. 178).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(isBloodied(12, 25), isTrue);
    expect(isBloodied(13, 25), isFalse);
    expect(isBloodied(10, 20), isTrue);
    expect(isBloodied(0, 0), isFalse);
  });
}
