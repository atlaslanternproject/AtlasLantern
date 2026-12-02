// Misure del carosello "Scegli il dado" in base alla grandezza dello schermo,
// e pagina di partenza del carosello "infinito".
// Solo calcoli (niente widget): coperto da test/dice_carousel_layout_test.dart.
// Se i dadi sono troppo piccoli/grandi o se ne vedono troppi: cambiare le costanti qui.
import 'dart:math' as math;
import '../../theme/atlas_layout.dart';
import '../dice_type.dart';

class DiceCarouselLayout {
  const DiceCarouselLayout({
    required this.viewportFraction,
    required this.diceSize,
  });

  /// Parte della larghezza occupata da ogni dado (0,55 = un dado + pezzi dei vicini).
  final double viewportFraction;

  /// Lato del dado non selezionato; il selezionato è ingrandito di [selectedScale].
  final double diceSize;

  // Valori del telefono: identici a prima del 01/12/2026 (non cambiarli).
  static const double phoneFraction = .55;
  static const double phoneDiceSize = 150;

  // Soglie di larghezza: dal file unico delle misure (atlas_layout.dart).
  static const double tabletMinWidth = AtlasLayout.tabletMinWidth;
  static const double desktopMinWidth = AtlasLayout.computerMinWidth;

  // Dadi interi visibili insieme su tablet e computer.
  static const int tabletVisible = 3;
  static const int desktopVisible = 5;

  // Limiti della grandezza del dado su tablet e computer.
  static const double minDiceSize = 140;
  static const double maxDiceSize = 210;
  static const double _slotShare = .62; // parte dello spazio di un dado occupata dal dado

  /// Ingrandimento del dado selezionato (come in dice_selector_page.dart).
  static const double selectedScale = 1.25;

  /// [width]/[height]: spazio disponibile per il carosello.
  factory DiceCarouselLayout.forSize(double width, double height) {
    if (width < tabletMinWidth) {
      return const DiceCarouselLayout(
        viewportFraction: phoneFraction,
        diceSize: phoneDiceSize,
      );
    }
    final visible = width < desktopMinWidth ? tabletVisible : desktopVisible;
    final fraction = 1 / visible;
    var size = (width * fraction * _slotShare).clamp(minDiceSize, maxDiceSize);
    // Il dado selezionato deve stare in altezza anche su finestre basse.
    size = math.min(size, height * .8 / selectedScale);
    return DiceCarouselLayout(
      viewportFraction: fraction,
      diceSize: math.max(size, 100),
    );
  }
}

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
