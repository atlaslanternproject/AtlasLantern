// Base comune delle scene animate degli stili (Aspetto > Stile, 08/12/2026).
// Ogni scena è un disegno che dipende SOLO dal tempo [t] (millisecondi): niente stato
// che cresce, quindi niente scatti né memoria che si accumula; con "Riduci
// animazioni" si disegna una volta sola, ferma (t = sceneStillTime).
// Posizioni "a caso" ma sempre uguali: SceneDots, con un seme fisso.
// Colore: l'inchiostro dello stile (textureInk: l'accento per le classi) e, per
// scintille e riflessi, i colori in più dello stile (AtlasStyle.extra, nel tema).
// Forza di tutte le scene: sceneStrength in core/theme/atlas_selection.dart (più basso =
// più tenue; lo usano anche i controlli dei contrasti delle card).
import 'dart:math' as math;
import 'dart:ui';
import '../../../theme/atlas_selection.dart' show sceneStrength;


/// Istante disegnato quando le animazioni sono ridotte (scena ferma).
const double sceneStillTime = 4000;

abstract class StyleScene {
  const StyleScene();

  /// Disegna la scena all'istante [t] (ms) con l'inchiostro [ink] e i colori in più
  /// dello stile [extra] (scintille, riflessi: AtlasStyle.extra).
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra);

  /// Intervallo minimo tra due disegni di QUESTA scena (ms). Le scene lente e pesanti
  /// possono disegnarsi meno spesso (es. Stregone: 66 = 15 al secondo).
  int get frameGapMs => 33;
}

/// [c] con opacità [a] × sceneStrength.
Color sceneInk(Color c, double a) => c.withValues(alpha: (a * sceneStrength).clamp(0.0, 1.0));

/// Parte decimale (per i movimenti che ricominciano: x % 1).
double frac(double x) => x - x.floorToDouble();

/// Valori "a caso" sempre uguali (seme fisso): n righe di k numeri tra 0 e 1.
class SceneDots {
  SceneDots(int seed, int n, int k) {
    final r = math.Random(seed);
    rows = List.generate(n, (_) => List.generate(k, (_) => r.nextDouble()));
  }

  late final List<List<double>> rows;
}

/// Numero tra [a] e [b] da un valore 0..1.
double lerpRange(double a, double b, double t) => a + (b - a) * t;

/// Pennello per linee.
Paint stroke(Color c, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..color = c;

/// Pennello pieno.
Paint fill(Color c) => Paint()..color = c;
