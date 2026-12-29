// REG125 — Punti esperienza e avanzamento (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tabella', () {
    expect(xpForLevel(10), 64000);
    expect(levelForXp(6500), 5);
    expect(levelForXp(6499), 4);
    expect(xpToNextLevel(7000), 7000);
    expect(levelForXp(400000), 20);
    expect(bonusFeatsBeyond20(415000), 2);
  });
}
