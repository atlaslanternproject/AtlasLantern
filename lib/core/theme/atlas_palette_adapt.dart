// Tavolozze per l'accessibilità (Impostazioni > Accessibilità, 03/12/2026):
// partendo dalla palette scura o chiara cambia SOLO i colori che hanno un
// significato (riuscito, errore, avviso, oro, scelta) per chi vede i colori in
// modo diverso, più l'"alto contrasto" (testi secondari e bordi più marcati).
// I simboli accanto ai colori (icone di errore, spunta, lucchetto) restano sempre:
// il colore non è mai l'unico segnale.
// Se una tinta non si distingue bene: cambiarla nelle tabelle qui sotto.
import 'package:flutter/material.dart';
import 'atlas_palette.dart';

/// Codici salvati (non cambiarli: si perderebbero le scelte).
const String colorVisionNone = 'none';
const String colorVisionProtanopia = 'protanopia';
const String colorVisionDeuteranopia = 'deuteranopia';
const String colorVisionTritanopia = 'tritanopia';
const String colorVisionAchromatopsia = 'achromatopsia';
const List<String> colorVisionModes = [
  colorVisionNone,
  colorVisionProtanopia,
  colorVisionDeuteranopia,
  colorVisionTritanopia,
  colorVisionAchromatopsia,
];

/// Palette con la visione dei colori e l'alto contrasto scelti.
AtlasPalette adaptPalette(
  AtlasPalette base, {
  required bool light,
  String colorVision = colorVisionNone,
  bool highContrast = false,
}) {
  var p = switch (colorVision) {
    colorVisionProtanopia || colorVisionDeuteranopia => _redGreen(base, light),
    colorVisionTritanopia => _blueYellow(base, light),
    colorVisionAchromatopsia => _grayscale(base, light),
    _ => base,
  };
  if (highContrast) p = _highContrast(p, light);
  return p;
}

/// Colori dei componenti Material (campi, interruttori, pulsanti, focus) ricavati
/// dalla palette. Senza scelte di accessibilità: ESATTAMENTE quelli di prima.
/// Prima del 07/12/2026 non seguivano le scelte: errori dei campi sempre rossi,
/// pulsanti e interruttori colorati anche con l'acromatopsia, bordi invariati.
ColorScheme adaptScheme(
  AtlasPalette p, {
  required Brightness brightness,
  String colorVision = colorVisionNone,
  bool highContrast = false,
}) {
  var scheme = ColorScheme.fromSeed(
    seedColor: p.primary,
    brightness: brightness,
    // Acromatopsia: schema senza colore (altrimenti Material ne aggiunge uno).
    dynamicSchemeVariant: colorVision == colorVisionAchromatopsia
        ? DynamicSchemeVariant.monochrome
        : DynamicSchemeVariant.tonalSpot,
  );
  if (colorVision != colorVisionNone) {
    scheme = scheme.copyWith(error: p.error, onError: _onColor(p.error));
  }
  if (highContrast) {
    scheme = scheme.copyWith(
      outline: p.border,
      outlineVariant: p.border,
      onSurfaceVariant: p.textSecondary,
    );
  }
  return scheme;
}

/// Testo leggibile sopra [c]: nero sui colori chiari, bianco sugli scuri.
Color _onColor(Color c) => c.computeLuminance() > 0.4 ? Colors.black : Colors.white;

/// Rosso/verde poco distinti: "riuscito" diventa blu, "errore" arancione.
AtlasPalette _redGreen(AtlasPalette p, bool light) {
  // Chiaro: valori del 08/12/2026 sera (DA-CONFERMARE n. 13): ≥ 4,5 su tutte le tinte
  // degli stili; errore rosso scuro perché l'arancione si confondeva con l'avviso.
  final ok = light ? const Color(0xFF195BA1) : const Color(0xFF64B5FF);
  final bad = light ? const Color(0xFF5E0B16) : const Color(0xFFFF9F1C);
  return p.copyWith(
    success: ok,
    error: bad,
    errorBase: bad,
    errorStrong: light ? const Color(0xFF9A4D00) : const Color(0xFFD97A00),
    warning: light ? const Color(0xFF6B5800) : const Color(0xFFFFE066),
  );
}

/// Blu/giallo poco distinti: "avviso" diventa magenta, l'oro più rosato.
AtlasPalette _blueYellow(AtlasPalette p, bool light) => p.copyWith(
      warning: light ? const Color(0xFFA3127A) : const Color(0xFFFF6FCF),
      gold: light ? const Color(0xFF9C2F4A) : const Color(0xFFFF8FA3),
      emblemFlame: light ? const Color(0xFF9C2F4A) : const Color(0xFFFF8FA3),
    );

/// Nessun colore: i colori con significato diventano grigi della stessa luminosità.
/// Errore del tema scuro: grigio più chiaro (#8F8F8F, DA-CONFERMARE n. 13), perché il
/// grigio del rosso si leggeva poco sulle tinte degli stili.
AtlasPalette _grayscale(AtlasPalette p, bool light) {
  final primary = _gray(p.primary);
  return p.copyWith(
    primary: primary,
    onPrimary: _onColor(primary),
    success: _gray(p.success),
    error: light ? _gray(p.error) : const Color(0xFF8F8F8F),
    errorBase: _gray(p.errorBase),
    errorStrong: _gray(p.errorStrong),
    warning: _gray(p.warning),
    gold: _gray(p.gold),
    navActive: _gray(p.navActive),
    emblemLine: _gray(p.emblemLine),
    emblemFlame: _gray(p.emblemFlame),
    textureInk: _gray(p.textureInk),
    diceStage: _gray(p.diceStage),
    background: _gray(p.background),
    backgroundSecondary: _gray(p.backgroundSecondary),
    surface: _gray(p.surface),
    border: _gray(p.border),
    raisedSurface: _gray(p.raisedSurface),
  );
}

/// Testi secondari e bordi più marcati.
AtlasPalette _highContrast(AtlasPalette p, bool light) => light
    ? p.copyWith(
        textSecondary: const Color(0xFF0B1B2E),
        textMuted: const Color(0xFF22344A),
        textFaint: const Color(0xFF5D6F82),
        border: const Color(0xFF34475C),
      )
    : p.copyWith(
        textSecondary: Colors.white,
        textMuted: const Color(0xE6FFFFFF),
        textFaint: const Color(0x99FFFFFF),
        border: const Color(0xB3FFFFFF),
      );

/// Grigio con la stessa luminosità percepita (stessa trasparenza).
Color _gray(Color c) {
  final l = (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b).clamp(0.0, 1.0);
  return Color.from(alpha: c.a, red: l, green: l, blue: l);
}
