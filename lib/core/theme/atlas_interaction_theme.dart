// Riscontro dei PULSANTI sul computer (correzioni del 09/12/2026, punto 2), per tutti
// i pulsanti Material dell'app in un colpo solo (ElevatedButton, FilledButton,
// OutlinedButton, TextButton, IconButton):
// - puntatore a mano;
// - al passaggio del mouse alone del colore dello stile (ombra colorata), in 150 ms;
// - con il tasto Tab contorno ben visibile del colore dello stile.
// Card, riquadri, luoghi e voci della barra usano invece AtlasHover (stesso aspetto).
// Le scelte fatte nei singoli pulsanti (styleFrom) restano: qui solo quello che manca.
// Se l'alone è troppo forte: _glowElevation.
import 'package:flutter/material.dart';
import '../widgets/common/atlas_hover.dart';
import 'atlas_palette.dart';

const double _glowElevation = 6;

ButtonStyle _style(AtlasPalette p) => ButtonStyle(
      animationDuration: AtlasHoverStyle.duration,
      mouseCursor: const WidgetStateMouseCursor.fromMap({
        WidgetState.disabled: SystemMouseCursors.basic,
        WidgetState.any: SystemMouseCursors.click,
      }),
      shadowColor: WidgetStatePropertyAll(p.primary),
      elevation: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.hovered) && !s.contains(WidgetState.disabled) ? _glowElevation : null,
      ),
      side: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.focused)
            ? BorderSide(color: p.primary, width: AtlasHoverStyle.focusWidth)
            : null,
      ),
    );

/// [base] con il riscontro dei pulsanti (colori da [p], la tavolozza dello stile).
ThemeData withButtonFeedback(ThemeData base, AtlasPalette p) {
  final s = _style(p);
  return base.copyWith(
    elevatedButtonTheme: ElevatedButtonThemeData(style: s),
    filledButtonTheme: FilledButtonThemeData(style: s),
    outlinedButtonTheme: OutlinedButtonThemeData(style: s),
    textButtonTheme: TextButtonThemeData(style: s),
    iconButtonTheme: IconButtonThemeData(style: s),
  );
}
