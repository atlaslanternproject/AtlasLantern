// Tema dell'app: scuro (predefinito), chiaro o come il dispositivo, scelto in
// Impostazioni > Aspetto. I colori dei widget vengono da AtlasPalette
// (context.atlas...).
// Caratteri (decisione del 03/12/2026): Alegreya per tutti i testi, Cinzel per i
// titoli (atlas_typography.dart). [fontFamily] = 'Lexend' se è attivo il carattere
// per la dislessia: allora Lexend vale per TUTTO, titoli compresi.
// Numeri: cifre "allineate" (lnum) ovunque, perché Alegreya di serie usa cifre
// all'antica, meno leggibili in punteggi e dadi. Se un numero sembra strano: _figures.
// [colorVision] e [highContrast]: tavolozze di Accessibilità (atlas_palette_adapt.dart).
// [style]: stile di Aspetto (Pietra, Pergamena, classi: atlas_style_palette.dart).
import 'package:flutter/material.dart';
import 'atlas_interaction_theme.dart';
import 'atlas_palette.dart';
import 'atlas_palette_adapt.dart';
import 'atlas_style.dart';
import 'atlas_style_palette.dart';
import 'atlas_texture_kinds.dart';
import 'atlas_typography.dart';

/// Cifre allineate e della stessa larghezza (colonne di numeri ordinate).
const List<FontFeature> _figures = [
  FontFeature.liningFigures(),
  FontFeature.tabularFigures(),
];

ThemeData buildAppTheme({
  String? fontFamily,
  bool light = false,
  String colorVision = colorVisionNone,
  bool highContrast = false,
  String style = textureParchment,
  bool reduceMotion = false,
}) {
  // Stile (Aspetto) prima, poi daltonismo e alto contrasto: questi vincono sempre.
  final palette = adaptPalette(
    styledPalette(light ? AtlasPalette.light : AtlasPalette.dark, atlasStyleOf(style), light: light),
    light: light,
    colorVision: colorVision,
    highContrast: highContrast,
  );
  final brightness = light ? Brightness.light : Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: fontFamily ?? atlasBodyFont,
    scaffoldBackgroundColor: palette.background,
    // Aree toccabili di almeno 48 px anche su computer e sito (regola di CLAUDE.md).
    materialTapTargetSize: MaterialTapTargetSize.padded,
    // Colori dei componenti Material (campi, interruttori, pulsanti): seguono anche
    // loro il daltonismo e l'alto contrasto (correzione del 07/12/2026).
    colorScheme: adaptScheme(palette,
        brightness: brightness, colorVision: colorVision, highContrast: highContrast),
    extensions: [palette],
  );
  // Pulsanti: mano, alone e contorno con Tab (atlas_interaction_theme.dart).
  return withButtonFeedback(base.copyWith(textTheme: _withFigures(base.textTheme)), palette,
      style: style, reduceMotion: reduceMotion);
}

/// Stessi stili del tema, con le cifre allineate in tutti.
TextTheme _withFigures(TextTheme t) {
  TextStyle? f(TextStyle? s) => s?.copyWith(fontFeatures: _figures);
  return t.copyWith(
    displayLarge: f(t.displayLarge),
    displayMedium: f(t.displayMedium),
    displaySmall: f(t.displaySmall),
    headlineLarge: f(t.headlineLarge),
    headlineMedium: f(t.headlineMedium),
    headlineSmall: f(t.headlineSmall),
    titleLarge: f(t.titleLarge),
    titleMedium: f(t.titleMedium),
    titleSmall: f(t.titleSmall),
    bodyLarge: f(t.bodyLarge),
    bodyMedium: f(t.bodyMedium),
    bodySmall: f(t.bodySmall),
    labelLarge: f(t.labelLarge),
    labelMedium: f(t.labelMedium),
    labelSmall: f(t.labelSmall),
  );
}

/// Tema predefinito (scuro, Alegreya, senza Lexend).
final ThemeData appTheme = buildAppTheme();
