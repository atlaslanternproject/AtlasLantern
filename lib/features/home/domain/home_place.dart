// Luoghi della mappa della Home (Q11-4, 09/12/2026, mockup risorse/mockup_q11/Main):
// Taverna = Personaggi, Biblioteca = Compendio, Tavolo da gioco = Campagne,
// Torre = Impostazioni, a rombo (correzioni del 09/12/2026: tolta la Fucina, i dadi
// restano dove sono). Solo DATI: dove stanno sulla mappa (in una
// tavola di 390 × 564, come il mockup) e quale voce della navigazione aprono.
// Codici stabili in inglese. Se un luogo è nel posto sbagliato: cambiare [at].
import 'dart:ui';

/// Misure della tavola su cui sono disegnati i luoghi (come il mockup).
const Size homeMapBoard = Size(390, 564);

enum HomePlace {
  tower(Offset(195, 128), navIndex: 4),
  library(Offset(78, 288), navIndex: 3),
  tavern(Offset(195, 432), navIndex: 1),
  table(Offset(312, 288), navIndex: 2);

  const HomePlace(this.at, {required this.navIndex});

  /// Centro del luogo sulla tavola.
  final Offset at;

  /// Voce della navigazione principale che apre.
  final int navIndex;
}

/// Ordine dei luoghi nella "Home a elenco" e per i lettori di schermo.
const List<HomePlace> homePlacesInOrder = [
  HomePlace.tavern,
  HomePlace.library,
  HomePlace.table,
  HomePlace.tower,
];

/// Strada dorata ad anello che unisce i quattro luoghi (coordinate della tavola).
Path homeRoad() => Path()
  ..moveTo(195, 146)
  ..cubicTo(140, 168, 84, 210, 78, 262)
  ..cubicTo(72, 330, 130, 400, 195, 414)
  ..cubicTo(260, 400, 318, 330, 312, 262)
  ..cubicTo(306, 210, 250, 168, 195, 146);
