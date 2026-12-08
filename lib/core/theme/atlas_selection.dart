// Fondi delle card e della SCELTA ATTIVA (08/12/2026 sera), UNICA fonte per tutte le
// pagine. Due problemi risolti:
// 1. Le card erano quasi trasparenti (bianco al 3 %): la scena animata dello stile
//    passava sotto il testo. Ora nel tema scuro la card ha un fondo quasi pieno
//    (cardCover): la scena resta visibile TRA le card, non sotto il testo.
//    Nel tema chiaro le card sono già bianche piene.
// 2. Il fondo della scelta attiva era l'accento al 25 %: con gli accenti chiari
//    (Chierico, Paladino) il testo non si leggeva più. Ora la tinta scende finché
//    titolo e descrizione arrivano a 4,5 (icone e spunta a 3) sul fondo PEGGIORE
//    (tinta dello sfondo + scena al massimo); se non basta, testi da readableOn.
// Gli accenti approvati non cambiano. Se la scelta attiva si vede poco: alzare
// selectionTintMin; se la scena si vede troppo sotto le card: alzare cardCover.
import 'package:flutter/painting.dart';
import 'atlas_palette.dart';

/// Forza delle scene animate (style_scenes/): opacità massima del loro inchiostro.
const double sceneStrength = 0.75;

/// Opacità del fondo delle card nel tema scuro (1 = piena). Q11-1 (contrasto AAA,
/// 08/12/2026): card PIENE, la scena si vede solo tra le card (prima 0,91: con la scena
/// dietro l'errore e il testo secondario non arrivavano ai nuovi minimi).
const double cardCover = 1.0;

/// Tinta dell'accento sulla scelta attiva: si parte da qui e si scende se serve.
const double selectionTintMax = 0.25;
const double selectionTintMin = 0.10;

/// Contrasto minimo del testo (icone e spunta usano il colore del titolo: oltre 3).
const double _textMin = 4.5;

/// Titolo e descrizione della scelta attiva: testo normale, quindi AAA (Q11-1).
const double selectionTextMin = 7;

/// Tinta massima della voce attiva della barra laterale (atlas_nav_item.dart).
const double navHighlightTint = 0.18;

/// Card del tema scuro: la tinta più chiara dello sfondo + il velo bianco di sempre,
/// quasi piena. Nel chiaro (card già piene) resta com'è.
Color coveredSurface(AtlasPalette p) => p.surface.a >= 1
    ? p.surface
    : Color.alphaBlend(p.surface, p.backgroundSecondary).withValues(alpha: cardCover);

/// I colori che possono stare sotto una card: le due tinte dello sfondo, con e senza
/// la scena al massimo, coperti dalla card.
List<Color> cardGrounds(AtlasPalette p) => [
      for (final bg in [p.background, p.backgroundSecondary])
        for (final under in [bg, Color.alphaBlend(p.textureInk.withValues(alpha: sceneStrength), bg)])
          Color.alphaBlend(p.surface, under),
    ];

/// Colori della scelta attiva, calcolati una volta per tema.
class AtlasSelection {
  const AtlasSelection({required this.tint, required this.title, required this.body, required this.icon});

  /// Opacità dell'accento sul fondo (tra selectionTintMin e selectionTintMax).
  final double tint;
  final Color title;
  final Color body;
  final Color icon;

  /// Fondo da disegnare (accento trasparente sopra la card).
  Color fill(AtlasPalette p) => p.primary.withValues(alpha: tint);

  /// Fondi reali sotto i testi (per i controlli).
  static List<Color> grounds(AtlasPalette p, double tint) => [
        for (final g in cardGrounds(p)) Color.alphaBlend(p.primary.withValues(alpha: tint), g),
      ];
}

double _worst(Color c, List<Color> on) =>
    on.map((g) => contrastRatio(c, g)).reduce((a, b) => a < b ? a : b);

final _cache = Expando<AtlasSelection>();

extension AtlasSelectionOf on AtlasPalette {
  /// Colori della scelta attiva per questa palette.
  AtlasSelection get selection => _cache[this] ??= _compute(this);

  /// Fondo della voce attiva della barra laterale: l'accento, tinta abbassata finché
  /// la voce (navActive) si legge (≥ 4,5) sulla barra.
  Color get navHighlight {
    var t = navHighlightTint;
    Color fill() => Color.alphaBlend(primary.withValues(alpha: t), raisedSurface);
    while (t > 0.04 && contrastRatio(navActive, fill()) < _textMin) {
      t -= 0.01;
    }
    return primary.withValues(alpha: t);
  }
}

AtlasSelection _compute(AtlasPalette p) {
  bool ok(double t) {
    final g = AtlasSelection.grounds(p, t);
    return _worst(p.textPrimary, g) >= selectionTextMin &&
        _worst(p.textSecondary, g) >= selectionTextMin;
  }

  // 1. la tinta scende a passi dell'1 % finché i testi del tema si leggono;
  for (var i = 0; i <= ((selectionTintMax - selectionTintMin) * 100).round(); i++) {
    final t = selectionTintMax - i / 100;
    if (ok(t)) return AtlasSelection(tint: t, title: p.textPrimary, body: p.textSecondary, icon: p.textPrimary);
  }
  // 2. non basta: tinta minima e testi scelti sul fondo (il più leggibile dei due).
  final mid = AtlasSelection.grounds(p, selectionTintMin)
      .reduce((a, b) => _worst(p.textPrimary, [a]) < _worst(p.textPrimary, [b]) ? a : b);
  final readable = p.readableOn(mid);
  return AtlasSelection(tint: selectionTintMin, title: readable, body: readable, icon: readable);
}

/// Opacità di riferimento di un segno "tipico" delle scene (prima di sceneStrength),
/// usata per misurare quanto si vede la scena (test/scene_visibility_test.dart).
const double sceneRefAlpha = 0.4;

/// Contrasto minimo dei segni della scena sul fondo (temi scuro e chiaro).
const double sceneMinContrast = 1.6;

/// Contrasto di un segno tipico della scena sul fondo in cui si vede meno.
double sceneMarkContrast(AtlasPalette p) => [p.background, p.backgroundSecondary]
    .map((bg) => contrastRatio(p.textureInk.withValues(alpha: sceneRefAlpha * sceneStrength), bg))
    .reduce((a, b) => a < b ? a : b);

/// Inchiostro della scena nel tema chiaro (08/12/2026): gli accenti chiari (es.
/// Paladino) sul fondo chiaro quasi non si vedevano. Si scurisce a passi del 2 %
/// finché il segno tipico arriva a sceneMinContrast. Il testo resta sulle card piene.
Color visibleSceneInk(AtlasPalette p) {
  var out = p;
  for (var i = 1; i <= 50 && sceneMarkContrast(out) < sceneMinContrast; i++) {
    out = p.copyWith(textureInk: Color.lerp(p.textureInk, const Color(0xFF000000), i * 0.02));
  }
  return out.textureInk;
}

/// Maschera delle scene (non un colore che si vede): bianco pieno per disegnare una
/// forma una volta sola e poi colorarla con l'inchiostro (scena dello Stregone).
const Color sceneMask = Color(0xFFFFFFFF);
