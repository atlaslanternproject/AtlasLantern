// REG037 — Torce, lanterne e luci: lib/rules/oggetti/reg037_luci.dart.
// Esempio della regola: torcia accesa (60 minuti), passano 55 minuti → promemoria; altri 10 → spenta.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG037: Torce, lanterne e luci', () {
    const torch = LightTimer.lit(60);
    expect(torch.advance(55).needsReminder, isTrue);
    expect(torch.advance(40).needsReminder, isFalse);
    expect(torch.advance(55).advance(10).isOut, isTrue);
    expect(torch.advance(70).remainingMinutes, 0);
  });
}
