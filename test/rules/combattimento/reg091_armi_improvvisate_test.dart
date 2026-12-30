// REG091 — Armi improvvisate (SRD 5.2.1 p. 183).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dati', () {
    expect(improvisedDamageDice, '1d4');
    expect(improvisedThrowRangeFt, (20, 60));
    expect(improvisedProficiency(3), 0);
  });
}
