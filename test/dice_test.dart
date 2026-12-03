// Dadi (Riordino dadi, 03/12/2026): il numero di facce è in un solo punto
// (dice_type.dart) e il tiro automatico resta sempre tra 1 e il numero di facce.
// Se fallisce: controllare DiceTypeSides o DiceService.
import 'package:atlaslantern_flutter/core/dice/dice_roll_result.dart';
import 'package:atlaslantern_flutter/core/dice/dice_service.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('numero di facce', () {
    expect([for (final d in DiceType.values) d.sides], [3, 4, 6, 8, 10, 12, 20, 100]);
  });

  test('il tiro resta tra 1 e il numero di facce', () {
    final service = DiceService();
    for (final d in DiceType.values) {
      for (var i = 0; i < 300; i++) {
        final r = service.roll(d, modifier: 2);
        expect(r.naturalRoll, inInclusiveRange(1, d.sides));
        expect(r.total, r.naturalRoll + 2);
      }
    }
  });

  test('critico e fallimento critico solo sul d20 naturale', () {
    DiceRollResult r(DiceType d, int n) =>
        DiceRollResult(diceType: d, naturalRoll: n, modifier: 0, total: n);
    expect(r(DiceType.d20, 20).isCritical, isTrue);
    expect(r(DiceType.d20, 1).isCriticalFailure, isTrue);
    expect(r(DiceType.d6, 6).isCritical, isFalse);
  });
}
