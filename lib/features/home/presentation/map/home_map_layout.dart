// Misure della mappa della Home (Q11-4, 09/12/2026): adatta la tavola 390 × 564 dei
// luoghi allo spazio disponibile (telefono, tablet, computer), centrata, senza
// deformarla; sul computer non si ingrandisce oltre [_maxScale]. Dice anche dove
// stanno le etichette toccabili dei luoghi (sotto il disegno, come nel mockup).
// Lo usano sia il disegno (home_map_painter.dart) sia i pulsanti (home_map.dart):
// così disegno e tocco coincidono sempre. Se le etichette coprono i disegni: _labelDy.
import 'dart:math' as math;
import 'dart:ui';
import '../../domain/home_place.dart';

/// Ingrandimento massimo della tavola (schermi grandi): la mappa cresce in proporzione
/// con lo spazio, fino a qui (correzioni del 09/12/2026, punto 6; prima 1,6).
const double _maxScale = 2.4;

/// Distanza dell'etichetta dal centro del luogo (unità della tavola, dal mockup).
const Map<HomePlace, double> _labelDy = {
  HomePlace.tower: 52,
  HomePlace.library: 58,
  HomePlace.tavern: 56,
  HomePlace.table: 56,
};

class HomeMapFit {
  /// [room] = spazio lasciato libero sotto la tavola per le etichette più basse
  /// (cresce con il testo: home_map.dart), così non coprono i disegni.
  HomeMapFit(Size size, {double room = 0})
    : scale = math.min(
        _maxScale,
        math.min(
          size.width / homeMapBoard.width,
          math.max(1.0, size.height - room) / homeMapBoard.height,
        ),
      ) {
    offset = Offset(
      (size.width - homeMapBoard.width * scale) / 2,
      (size.height - room - homeMapBoard.height * scale) / 2,
    );
  }

  /// Ingrandimento della tavola.
  final double scale;

  /// Angolo in alto a sinistra della tavola nello spazio della mappa.
  late final Offset offset;

  /// Centro del luogo nello spazio della mappa.
  Offset placeAt(HomePlace p) => offset + p.at * scale;

  /// Punto in alto al centro dell'etichetta del luogo.
  Offset labelAt(HomePlace p) =>
      offset + (p.at + Offset(0, _labelDy[p]!)) * scale;
}
