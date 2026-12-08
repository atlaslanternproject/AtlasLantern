// Colori di uno stile di classe (Aspetto > Stile, 08/12/2026), applicati alla palette
// PRIMA del daltonismo e dell'alto contrasto (che hanno sempre la precedenza:
// app_theme.dart). Cambiano solo: sfondo (le due tinte), accento (primary, voce
// attiva della barra, linee del logo), testo dei pulsanti e inchiostro dei segni.
// NON cambiano i colori con un significato: successo, errore, avviso, oro, danni,
// rarità, scuole. Pietra, Pergamena e Nessuno: palette di Atlas invariata, tranne
// le card (quasi piene nel tema scuro per TUTTI gli stili: atlas_selection.dart).
// Leggibilità garantita dal calcolo: accento e testi tenui si scuriscono (tema chiaro)
// o si schiariscono (scuro) a piccoli passi finché il contrasto arriva a 4,5.
// Se un colore viene troppo spento: cambiare l'accento in atlas_style.dart.
import 'package:flutter/painting.dart';
import 'atlas_palette.dart';
import 'atlas_selection.dart';
import 'atlas_style.dart';

/// Contrasto minimo del testo tenue, dell'accento usato come testo e dei colori con un
/// significato (WCAG AA).
const double styleMinContrast = 4.5;

/// Contrasto minimo del testo principale e secondario (WCAG AAA, Q11-1 del 08/12/2026).
const double textStrongContrast = 7;

const Color _black = Color(0xFF000000);
const Color _white = Color(0xFFFFFFFF);

/// [c] schiarito o scurito a passi del 2 % finché arriva a [min] su tutti i fondi [on].
Color ensureContrast(Color c, List<Color> on, {required bool darken, double min = styleMinContrast}) {
  var out = c;
  for (var i = 1; i <= 50 && on.any((b) => contrastRatio(out, b) < min); i++) {
    out = Color.lerp(c, darken ? _black : _white, i * 0.02)!;
  }
  return out;
}

/// Palette dello stile, con le card quasi piene nel tema scuro (tutti gli stili:
/// la scena non passa sotto il testo, atlas_selection.dart).
AtlasPalette styledPalette(AtlasPalette base, AtlasStyle style, {required bool light}) {
  var p = _tinted(base, style, light: light);
  // Nel chiaro l'inchiostro della scena si scurisce finché la scena si vede.
  p = p.copyWith(surface: coveredSurface(p), textureInk: light ? visibleSceneInk(p) : null);
  return readablePalette(p, light: light);
}

/// Contrasto AAA (Q11-1, 08/12/2026) su sfondo E card, per TUTTI gli stili: testo
/// principale e secondario ≥ 7, testo tenue e accento ≥ 4,5. I colori con un
/// significato non si toccano qui (sono uguali in tutti gli stili: atlas_palette.dart).
AtlasPalette readablePalette(AtlasPalette p, {required bool light}) {
  final on = [p.background, p.backgroundSecondary, ...cardGrounds(p)];
  final primary = ensureContrast(p.primary, on, darken: light);
  final onPrimary = contrastRatio(p.onPrimary, primary) >= contrastRatio(p.textPrimary, primary)
      ? p.onPrimary
      : p.textPrimary;
  return p.copyWith(
    textPrimary: ensureContrast(p.textPrimary, on, darken: light, min: textStrongContrast),
    textSecondary: ensureContrast(p.textSecondary, on, darken: light, min: textStrongContrast),
    textMuted: ensureContrast(p.textMuted, on, darken: light),
    primary: primary,
    onPrimary: onPrimary,
    navActive: ensureContrast(p.navActive, on, darken: light),
    emblemLine: ensureContrast(p.emblemLine, on, darken: light),
  );
}

AtlasPalette _tinted(AtlasPalette base, AtlasStyle style, {required bool light}) {
  final accent = style.accent;
  final tints = light ? style.light : style.dark;
  if (accent == null || tints == null) return base;
  // Il fondo "peggiore" per il testo: il più scuro nel chiaro, il più chiaro nello scuro.
  final worst = tints.reduce((a, b) =>
      (a.computeLuminance() < b.computeLuminance()) == light ? a : b);
  final on = [worst, if (light) base.surface];
  final primary = ensureContrast(accent, on, darken: light);
  // Testo dei pulsanti: tra i due testi del tema, quello che si legge meglio.
  final onPrimary = contrastRatio(base.onPrimary, primary) >= contrastRatio(base.textPrimary, primary)
      ? base.onPrimary
      : base.textPrimary;
  return base.copyWith(
    background: tints.last,
    backgroundSecondary: tints.first,
    primary: primary,
    onPrimary: onPrimary,
    navActive: primary,
    emblemLine: primary,
    textSecondary: ensureContrast(base.textSecondary, on, darken: light),
    textMuted: ensureContrast(base.textMuted, on, darken: light),
    textureInk: accent,
  );
}
