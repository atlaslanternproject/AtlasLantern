// Luoghi della mappa della Home (Q11-4, 09/12/2026, mockup risorse/mockup_q11/Main):
// Taverna = Personaggi, Biblioteca = Compendio, Tavolo da gioco = Campagne,
// Fucina = Dadi, Torre = Impostazioni. Solo DATI: dove stanno sulla mappa (in una
// tavola di 390 × 564, come il mockup) e quale voce della navigazione aprono.
// Codici stabili in inglese. Se un luogo è nel posto sbagliato: cambiare [at].
import 'dart:ui';

/// Misure della tavola su cui sono disegnati i luoghi (come il mockup).
const Size homeMapBoard = Size(390, 564);

enum HomePlace {
  tower(Offset(300, 96), navIndex: 4),
  library(Offset(92, 150), navIndex: 3),
  tavern(Offset(112, 372), navIndex: 1),
  table(Offset(286, 316), navIndex: 2),
  forge(Offset(272, 492));

  const HomePlace(this.at, {this.navIndex});

  /// Centro del luogo sulla tavola.
  final Offset at;

  /// Voce della navigazione principale che apre (null = Fucina: apre i dadi).
  final int? navIndex;
}

/// Ordine dei luoghi nella "Home a elenco" e per i lettori di schermo.
const List<HomePlace> homePlacesInOrder = [
  HomePlace.tavern,
  HomePlace.library,
  HomePlace.table,
  HomePlace.forge,
  HomePlace.tower,
];

/// Strada dorata che unisce i luoghi (coordinate della tavola, dal mockup).
Path homeRoad() => Path()
  ..moveTo(300, 112)
  ..cubicTo(230, 140, 150, 120, 92, 176)
  ..cubicTo(34, 232, 60, 300, 112, 372)
  ..cubicTo(164, 444, 220, 330, 286, 322)
  ..cubicTo(352, 314, 300, 430, 272, 488);
