// Test del carosello "Scegli il dado": dado di partenza e misure per larghezza.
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

  group('DiceCarouselLayout.forSize', () {
    test('telefono: identico a prima (0,55 e dado da 150)', () {
      for (final width in [320.0, 390.0, 599.0]) {
        final layout = DiceCarouselLayout.forSize(width, 500);
        expect(layout.viewportFraction, .55, reason: '$width');
        expect(layout.diceSize, 150, reason: '$width');
      }
    });

    test('tablet: 3 dadi; computer: 5 dadi', () {
      expect(DiceCarouselLayout.forSize(800, 600).viewportFraction, 1 / 3);
      expect(DiceCarouselLayout.forSize(1099, 600).viewportFraction, 1 / 3);
      expect(DiceCarouselLayout.forSize(1100, 600).viewportFraction, 1 / 5);
      expect(DiceCarouselLayout.forSize(1670, 600).viewportFraction, 1 / 5);
    });

    test('grandezza del dado entro i limiti, né minuscola né enorme', () {
      for (final width in [600.0, 800.0, 1100.0, 1670.0, 2560.0, 4000.0]) {
        final size = DiceCarouselLayout.forSize(width, 800).diceSize;
        expect(size, greaterThanOrEqualTo(DiceCarouselLayout.minDiceSize),
            reason: '$width');
        expect(size, lessThanOrEqualTo(DiceCarouselLayout.maxDiceSize),
            reason: '$width');
      }
    });

    test('il dado selezionato sta in un singolo spazio (non tocca i vicini)', () {
      for (final width in [600.0, 800.0, 1100.0, 1670.0]) {
        final l = DiceCarouselLayout.forSize(width, 800);
        expect(l.diceSize * DiceCarouselLayout.selectedScale,
            lessThanOrEqualTo(width * l.viewportFraction),
            reason: '$width');
      }
    });

    test('finestra bassa: il dado si rimpicciolisce per stare in altezza', () {
      final l = DiceCarouselLayout.forSize(1670, 200);
      expect(l.diceSize * DiceCarouselLayout.selectedScale,
          lessThanOrEqualTo(200));
    });
  });
}
