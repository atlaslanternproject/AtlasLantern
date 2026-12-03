// Tema dell'app: scuro (predefinito), chiaro o come il dispositivo, scelto in
// Impostazioni > Aspetto. I colori dei widget vengono da AtlasPalette
// (context.atlas...). [fontFamily]: 'Lexend' se è attivo il carattere per la dislessia.
import 'package:flutter/material.dart';
import 'atlas_palette.dart';

ThemeData buildAppTheme({String? fontFamily, bool light = false}) {
  final palette = light ? AtlasPalette.light : AtlasPalette.dark;
  final brightness = light ? Brightness.light : Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: palette.background,
    // Aree toccabili di almeno 48 px anche su computer e sito (regola di CLAUDE.md).
    materialTapTargetSize: MaterialTapTargetSize.padded,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ),
    extensions: [palette],
  );
}

/// Tema predefinito (scuro, senza Lexend).
final ThemeData appTheme = buildAppTheme();
