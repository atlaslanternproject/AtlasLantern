// Riscontro dei PULSANTI sul computer (correzioni del 09/12/2026, punto 2), per tutti
// i pulsanti Material dell'app in un colpo solo (ElevatedButton, FilledButton,
// OutlinedButton, TextButton, IconButton):
// - puntatore a mano;
// - al passaggio del mouse alone del colore dello stile (ombra colorata), in 150 ms;
// - con il tasto Tab contorno ben visibile del colore dello stile.
// Card, riquadri, luoghi e voci della barra usano invece AtlasHover (stesso aspetto).
// Le scelte fatte nei singoli pulsanti (styleFrom) restano: qui solo quello che manca.
// Stili delle classi (Q11-5, tranne il Bardo): al tocco di Elevated, Filled e Outlined
// il bagliore della classe (class_glow_splash.dart).
// Se l'alone è troppo forte: _glowElevation.
import 'package:flutter/material.dart';
import '../widgets/common/atlas_hover.dart';
import 'atlas_palette.dart';
import 'atlas_style.dart';
import 'class_glow_splash.dart';

const double _glowElevation = 6;

ButtonStyle _style(AtlasPalette p, [InteractiveInkFeatureFactory? splash]) => ButtonStyle(
      splashFactory: splash,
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
/// [style] = stile scelto in Aspetto; [reduceMotion] = "Riduci animazioni".
ThemeData withButtonFeedback(ThemeData base, AtlasPalette p, {String style = '', bool reduceMotion = false}) {
  final s = _style(p);
  // Bagliore della classe: colore della classe sui pulsanti chiari, colore del testo
  // sui pulsanti pieni (pieni = già del colore della classe, l'alone non si vedrebbe).
  final glow = atlasStyleOf(style).isClass && style != styleBard;
  ButtonStyle main(Color c) =>
      glow ? _style(p, ClassGlowSplashFactory(glow: c, reduceMotion: reduceMotion)) : s;
  return base.copyWith(
    elevatedButtonTheme: ElevatedButtonThemeData(style: main(p.primary)),
    filledButtonTheme: FilledButtonThemeData(style: main(base.colorScheme.onPrimary)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: main(p.primary)),
    textButtonTheme: TextButtonThemeData(style: s),
    iconButtonTheme: IconButtonThemeData(style: s),
  );
}
