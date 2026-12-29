// REG115 — Soffocamento (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fiato e indebolimento', () {
    expect(breathHoldSeconds(2), 180);
    expect(breathHoldSeconds(-1), 30);
    expect(breathHoldSeconds(-3), 30);
    expect(suffocationExhaustion(3), 3);
  });
}
