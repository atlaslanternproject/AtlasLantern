// REG100 — Salto in lungo e in alto (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(longJumpFt(15), 15);
    expect(longJumpFt(15, runningStart: false), 7);
    expect(highJumpFt(2), 5);
    expect(highJumpFt(2, runningStart: false), 2);
    expect(highJumpFt(-5), 0);
  });
}
