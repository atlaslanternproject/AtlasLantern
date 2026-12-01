// Test del carosello "Scegli il dado": dado di partenza.
// Se fallisce: controllare lib/core/dice/selector/dice_carousel_layout.dart.
import 'package:atlaslantern_flutter/core/dice/dice_picker.dart';
import 'package:atlaslantern_flutter/core/dice/selector/dice_carousel_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('diceCarouselStartPage', () {
    test('si apre sul dado richiesto (prima: chiesto d20 → D4)', () {
      for (final dice in DicePicker.all) {
        final page = diceCarouselStartPage(
          dice: dice,
          all: DicePicker.all,
          loopCount: 10000,
        );
        expect(DicePicker.all[page % DicePicker.all.length], dice,
            reason: dice.name);
        expect(page, greaterThan(1000), reason: 'resta lontano dai bordi');
      }
    });
  });
}
