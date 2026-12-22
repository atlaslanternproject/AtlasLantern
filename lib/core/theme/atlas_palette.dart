// Palette di AtlasLantern dentro il tema: UNICA fonte dei colori dei widget
// (si usa con context.atlas.nomeRuolo). Due versioni:
// - dark: ESATTAMENTE i colori usati fino alla v0.6.0 (aspetto invariato);
// - light: ricavata dalla palette Atlas (ghiaccio + blu + oro), APPROVATA il 02/12/2026.
// Se un colore non va bene: cambiarlo qui, vale per tutta l'app.
// Superfici: una sola "in rilievo" (raisedSurface: barra di navigazione, pop-up,
// riquadri) + il palco dei dadi (diceStage). Unificate nella tappa Uniformità
// (approvato il 02/12/2026: #1B1F2A nello scuro).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'atlas_colors.dart';

class AtlasPalette extends ThemeExtension<AtlasPalette> {
  const AtlasPalette({
    required this.background,
    required this.backgroundSecondary,
    required this.surface,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.error,
    required this.errorBase,
    required this.errorStrong,
    required this.success,
    required this.gold,
    required this.warning,
    required this.raisedSurface,
    required this.navActive,
    required this.diceStage,
    required this.scrim,
    required this.shadow,
    required this.emblemLine,
    required this.emblemFlame,
    required this.textureInk,
  });

  final Color background; // sfondo pagine (sfumatura con backgroundSecondary)
  final Color backgroundSecondary;
  final Color surface; // card
  final Color border;
  final Color primary; // azzurro Atlas: pulsanti, icone, selezione
  final Color onPrimary; // testo sopra primary
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint; // separatori leggeri
  final Color error; // testo/icone/bordi di errore
  final Color errorBase; // sfondo degli avvisi (usato con trasparenza)
  final Color errorStrong; // pulsante distruttivo (Esci)
  final Color success;
  final Color gold; // oro Atlas: accenti, dado scelto
  final Color warning; // avvisi (es. verifica email)
  final Color raisedSurface; // superficie in rilievo: navigazione, pop-up, riquadri
  final Color navActive; // voce attiva della barra
  final Color diceStage; // sfondo del carosello dei dadi
  final Color scrim; // velo scuro sopra un elemento (dado bloccato)
  final Color shadow;
  final Color emblemLine; // linee azzurre del logo (bussola) e di AtlasLoader
  final Color emblemFlame; // fiamma oro della lanterna del logo
  final Color textureInk; // segni della texture di sfondo (pergamena/pietra), usati molto trasparenti

  /// Scuro: valori identici a quelli scritti a mano fino alla v0.6.0.
  static const dark = AtlasPalette(
    background: AtlasColors.background,
    backgroundSecondary: AtlasColors.backgroundSecondary,
    surface: AtlasColors.card,
    border: AtlasColors.border,
    primary: AtlasColors.primary,
    onPrimary: AtlasColors.background, // blu notte: 6,7 sul pulsante azzurro (era bianco 2,8; ok del 08/12/2026)
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
    textMuted: Colors.white54,
    textFaint: Colors.white24,
    error: Color(0xFFFF6363), // Q11-1 (08/12/2026): ≥ 4,5 anche sulle card di tutti gli stili (era redAccent #FF5252)
    errorBase: Colors.red,
    errorStrong: Color(0xFFD32F2F), // Colors.red.shade700
    success: AtlasColors.success,
    gold: Color(0xFFD4AF37),
    warning: Colors.amber,
    raisedSurface: Color(0xFF1B1F2A),
    navActive: Colors.lightBlueAccent,
    diceStage: Color(0xFF08111F),
    scrim: Colors.black45,
    shadow: Colors.black,
    emblemLine: Color(0xFF8FCBFF), // dal logo approvato (03/12/2026)
    emblemFlame: Color(0xFFE8B964),
    textureInk: Color(0xFFE8D9B5), // carta chiara, su fondo scuro
  );

  /// Chiaro: approvato il 02/12/2026 (ghiaccio, blu Atlas scurito per il contrasto,
  /// oro scurito per leggersi sul bianco).
  static const light = AtlasPalette(
    background: Color(0xFFF3F7FB),
    backgroundSecondary: Color(0xFFDDEAF6),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFC7D5E3),
    primary: Color(0xFF1D6BB1), // 4,5 sullo sfondo (ok del 08/12/2026)
    onPrimary: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0B1B2E),
    textSecondary: Color(0xFF34475C),
    textMuted: Color(0xFF596A7C), // 4,5 (ok del 08/12/2026)
    textFaint: Color(0xFFB8C6D4),
    error: Color(0xFFAF251D), // ≥ 4,5 su tutte le tinte degli stili (ok del 08/12/2026 sera)
    errorBase: Color(0xFFB3261E),
    errorStrong: Color(0xFFB3261E),
    success: Color(0xFF256740), // ≥ 4,5 su tutte le tinte degli stili (ok del 08/12/2026 sera)
    gold: Color(0xFF73570D), // ≥ 4,5 su tutte le tinte degli stili (ok del 08/12/2026 sera)
    warning: Color(0xFF805100), // ≥ 4,5 su tutte le tinte degli stili (ok del 08/12/2026 sera)
    raisedSurface: Color(0xFFFFFFFF),
    navActive: Color(0xFF1E6FB8),
    diceStage: Color(0xFFE8F0F8),
    scrim: Color(0x33000000),
    shadow: Color(0xFF7A8796),
    emblemLine: Color(0xFF1E6FB8), // azzurro del logo scurito per il bianco
    emblemFlame: Color(0xFFB7811C), // oro del logo scurito per il bianco
    textureInk: Color(0xFF6B4E2A), // inchiostro bruno, su fondo chiaro
  );

  /// Copia con alcuni colori cambiati (tavolozze per l'accessibilità).
  @override
  AtlasPalette copyWith({
    Color? background,
    Color? backgroundSecondary,
    Color? surface,
    Color? border,
    Color? primary,
    Color? onPrimary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textFaint,
    Color? error,
    Color? errorBase,
    Color? errorStrong,
    Color? success,
    Color? gold,
    Color? warning,
    Color? raisedSurface,
    Color? navActive,
    Color? diceStage,
    Color? scrim,
    Color? shadow,
    Color? emblemLine,
    Color? emblemFlame,
    Color? textureInk,
  }) =>
      AtlasPalette(
        background: background ?? this.background,
        backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
        surface: surface ?? this.surface,
        border: border ?? this.border,
        primary: primary ?? this.primary,
        onPrimary: onPrimary ?? this.onPrimary,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textMuted: textMuted ?? this.textMuted,
        textFaint: textFaint ?? this.textFaint,
        error: error ?? this.error,
        errorBase: errorBase ?? this.errorBase,
        errorStrong: errorStrong ?? this.errorStrong,
        success: success ?? this.success,
        gold: gold ?? this.gold,
        warning: warning ?? this.warning,
        raisedSurface: raisedSurface ?? this.raisedSurface,
        navActive: navActive ?? this.navActive,
        diceStage: diceStage ?? this.diceStage,
        scrim: scrim ?? this.scrim,
        shadow: shadow ?? this.shadow,
        emblemLine: emblemLine ?? this.emblemLine,
        emblemFlame: emblemFlame ?? this.emblemFlame,
        textureInk: textureInk ?? this.textureInk,
      );

  @override
  AtlasPalette lerp(ThemeExtension<AtlasPalette>? other, double t) =>
      t < 0.5 ? this : (other as AtlasPalette? ?? this);
}

/// Scorciatoia: context.atlas.primary, context.atlas.textPrimary, ...
extension AtlasPaletteContext on BuildContext {
  AtlasPalette get atlas =>
      Theme.of(this).extension<AtlasPalette>() ?? AtlasPalette.dark;
}

/// Testo leggibile sopra un fondo qualunque (08/12/2026): tra i due testi del tema
/// (textPrimary e onPrimary, uno chiaro e uno scuro) sceglie quello con più contrasto.
/// Serve sui fondi che non sono il blu dei pulsanti: pulsanti rossi, facce dei dadi.
extension AtlasReadableOn on AtlasPalette {
  Color readableOn(Color background) =>
      contrastRatio(textPrimary, background) >= contrastRatio(onPrimary, background)
          ? textPrimary
          : onPrimary;
}

/// Contrasto tra un testo [a] e il fondo [b] (formula WCAG: 4,5 = minimo per il testo
/// normale). Un testo trasparente (es. bianco al 54 %) si misura come appare sul fondo.
double contrastRatio(Color a, Color b) {
  final la = Color.alphaBlend(a, b).computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}
