// Misure di pagina per telefono, tablet e computer: UNICA fonte (regola di CLAUDE.md,
// approvata il 02/12/2026). Ogni pagina le legge da qui, mai numeri scritti a mano.
// Solo calcoli (nessun widget disegnato): coperto da test/atlas_layout_test.dart.
// Se una pagina è troppo larga/stretta su un formato: cambiare i valori qui.
import 'dart:math' as math;
import 'package:flutter/widgets.dart' show BuildContext, MediaQuery;

enum AtlasFormFactor { phone, tablet, computer }

class AtlasLayout {
  AtlasLayout._();

  // Soglie di larghezza (pixel logici). Le usa anche il carosello dei dadi.
  static const double tabletMinWidth = 600;
  static const double computerMinWidth = 1100;

  /// Larghezza massima dei moduli (accesso, registrazione, verifica email, username).
  static const double formMaxWidth = 480;

  /// Larghezza massima del pop-up (uguale su tutti i formati).
  static const double popupMaxWidth = 420;

  /// Altezza massima dell'immagine d'ingresso su tablet e computer (parte dello schermo).
  static const double heroMaxHeightShare = .40;

  /// Proporzioni delle immagini d'ingresso (1600×900).
  static const double heroAspectRatio = 16 / 9;

  /// Larghezza massima dell'immagine d'ingresso rispetto alla sua altezza:
  /// oltre, ai lati si sfuma nello sfondo (il soggetto al centro resta intero).
  static const double heroMaxWidthPerHeight = 2.4;

  /// Area toccabile minima (regola fissa di CLAUDE.md).
  static const double minTouchTarget = 48;

  /// Testo massimo DENTRO le schede a misura fissa (carte e riquadri della Biblioteca,
  /// prove del 09/12/2026): il 130 % scelto in Aspetto; oltre (sistema al 200 %) la
  /// scheda non cresce e il testo resta al 130 %.
  static const double cardMaxTextScale = 1.3;

  /// Riga "stretta" (F5.7, 22/12/2026): larghezza divisa per la dimensione del testo sotto
  /// questa soglia (es. telefono da 320 px con testo al 200 %). Lì i comandi a destra di un
  /// testo vanno sulla riga sotto invece di uscire dallo schermo.
  static const double crampedRowWidth = 300;

  /// [width] = larghezza disponibile, [textScale] = quanto è ingrandito il testo (1 = 100 %).
  static bool isCramped(double width, double textScale) => width / textScale < crampedRowWidth;

  static AtlasFormFactor formFactor(double width) {
    if (width >= computerMinWidth) return AtlasFormFactor.computer;
    if (width >= tabletMinWidth) return AtlasFormFactor.tablet;
    return AtlasFormFactor.phone;
  }

  /// Lo schermo di [context] è un telefono?
  static bool isPhone(BuildContext context) => formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.phone;

  /// Margine laterale della pagina: 16 · 24 · 32.
  static double pageMargin(double width) => switch (formFactor(width)) {
        AtlasFormFactor.phone => 16,
        AtlasFormFactor.tablet => 24,
        AtlasFormFactor.computer => 32,
      };

  /// Larghezza massima delle pagine a elenco: tutta · 720 · 840.
  static double listMaxWidth(double width) => switch (formFactor(width)) {
        AtlasFormFactor.phone => double.infinity,
        AtlasFormFactor.tablet => 720,
        AtlasFormFactor.computer => 840,
      };

  /// Larghezza della barra di navigazione laterale (0 = barra in basso, telefono).
  static double sideNavWidth(double width) => switch (formFactor(width)) {
        AtlasFormFactor.phone => 0,
        AtlasFormFactor.tablet => 112,
        AtlasFormFactor.computer => 200,
      };

  /// Spazio a sinistra e a destra del contenuto largo al massimo [maxWidth],
  /// centrato in [available], mai meno del margine della pagina. Il formato
  /// (telefono/tablet/computer) si decide da [screenWidth], la larghezza dello schermo.
  static double sideInset(double available, double maxWidth, {double? screenWidth}) =>
      math.max(pageMargin(screenWidth ?? available), (available - maxWidth) / 2);

  /// Altezza dell'immagine d'ingresso: proporzioni 16:9, al massimo il 40%
  /// dello schermo su tablet e computer (sul telefono come prima).
  static double heroHeight(double width, double screenHeight) {
    final natural = width / heroAspectRatio;
    if (formFactor(width) == AtlasFormFactor.phone) return natural;
    return math.min(natural, screenHeight * heroMaxHeightShare);
  }

  // --- Biblioteca (correzioni del 09/12/2026, punto 5) ---

  /// Larghezza massima del contenuto della Biblioteca su tablet e computer.
  static const double libraryMaxWidth = 1100;

  /// Lato dei riquadri delle categorie su tablet e computer (al telefono: 3 colonne).
  static const double libraryTile = 180;

  /// Colonne sul telefono (come il mockup).
  static const int libraryPhoneColumns = 3;

  /// Griglia della Biblioteca in [available] (larghezza della pagina senza barra
  /// laterale): numero di colonne, lato dei riquadri e larghezza totale della griglia,
  /// che serve anche ad allineare titolo e ricerca. [gap] = spazio tra i riquadri.
  static ({int columns, double tile, double width}) libraryGrid(
    double available, {
    required double screenWidth,
    required double gap,
  }) {
    final inner = math.min(available - 2 * pageMargin(screenWidth), libraryMaxWidth);
    if (formFactor(screenWidth) == AtlasFormFactor.phone) {
      final tile = (inner - gap * (libraryPhoneColumns - 1)) / libraryPhoneColumns;
      return (columns: libraryPhoneColumns, tile: tile, width: inner);
    }
    final columns = math.max(1, ((inner + gap) / (libraryTile + gap)).floor());
    return (columns: columns, tile: libraryTile, width: columns * libraryTile + (columns - 1) * gap);
  }

  // --- Ricerca ovunque (mockup del 28/12/2026) ---

  /// Larghezza del riquadro "Cerca solo in" a destra dei risultati (solo computer).
  static const double searchFiltersWidth = 360;

  /// Larghezza del contenuto della ricerca: come la Biblioteca (al massimo [libraryMaxWidth]).
  static double searchContentWidth(double available, {required double screenWidth}) =>
      math.max(0, math.min(available - 2 * pageMargin(screenWidth), libraryMaxWidth));

  // --- Creazione guidata del personaggio (mockup 04_taverna, 29/12/2026) ---

  /// Larghezza del riquadro della voce scelta a destra delle scelte (solo computer).
  static const double creationSideWidth = 380;

  /// Altezza del panorama illustrato della creazione: telefono, tablet e computer.
  static const double creationPanoramaPhone = 88;
  static const double creationPanoramaLarge = 190;

  /// Larghezza della cornice del ritratto nella creazione: telefono, riquadro con i numeri
  /// (tablet e computer), passo Aspetto (tablet e computer).
  static const double creationFramePhone = 100;
  static const double creationFrameLarge = 150;
  static const double creationFrameAlone = 200;

  /// Lato più lungo di un'immagine caricata vista in grande (salvata a 512 px: oltre si sgrana).
  static const double imageViewerMax = 640;

  /// Larghezza del contenuto della creazione: come la Biblioteca.
  static double creationContentWidth(double available, {required double screenWidth}) =>
      searchContentWidth(available, screenWidth: screenWidth);

  // --- Scheda del personaggio (disegni 04_taverna, 30/12/2026) ---

  /// Colonna di sinistra, sempre in vista (solo computer), e riquadri a destra degli incantesimi.
  static const double sheetSideWidth = 404;
  static const double sheetInnerSideWidth = 240;

  /// Larghezza massima della scheda sul computer (disegni: 1176) e cornice del ritratto accanto ai numeri.
  static const double sheetMaxWidth = 1176;
  static const double sheetFrameLarge = 160;

  /// Larghezza del contenuto della scheda: sul computer fino a [sheetMaxWidth], altrimenti come gli elenchi.
  static double sheetContentWidth(double available, {required double screenWidth}) =>
      formFactor(screenWidth) == AtlasFormFactor.computer
          ? math.max(0, math.min(available - 2 * pageMargin(screenWidth), sheetMaxWidth))
          : available - 2 * sideInset(available, listMaxWidth(screenWidth), screenWidth: screenWidth);
}
