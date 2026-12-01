// Tema dell'app. [fontFamily]: 'Lexend' se in Aspetto è attivo il carattere per
// la dislessia (vale per tutti i testi che non scelgono un carattere proprio).
import 'package:flutter/material.dart';
import 'atlas_colors.dart';

ThemeData buildAppTheme({String? fontFamily}) => ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AtlasColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AtlasColors.primary,
        brightness: Brightness.dark,
      ),
    );

/// Tema predefinito (senza Lexend).
final ThemeData appTheme = buildAppTheme();
