// Pagina di partenza del carosello "infinito" di "Scegli il dado".
// Solo calcoli (niente widget): coperto da test/dice_carousel_layout_test.dart.
import 'dart:math' as math;
import '../dice_type.dart';

/// Pagina di partenza del carosello che mostra proprio [dice].
/// Prima si partiva da loopCount/2 + posizione, ma loopCount/2 non è multiplo del numero
/// dei dadi, quindi si apriva su un dado sbagliato (es. chiesto d20 → D4).
int diceCarouselStartPage({
  required DiceType dice,
  required List<DiceType> all,
  required int loopCount,
}) {
  final position = math.max(0, all.indexOf(dice));
  final middle = loopCount ~/ 2;
  return middle - (middle % all.length) + position;
}
