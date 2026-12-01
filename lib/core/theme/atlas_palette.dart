// Palette di AtlasLantern dentro il tema: UNICA fonte dei colori dei widget
// (si usa con context.atlas.nomeRuolo). Due versioni:
// - dark: ESATTAMENTE i colori usati fino alla v0.6.0 (aspetto invariato);
// - light: proposta del 01/12/2026, ricavata dalla palette Atlas (ghiaccio + blu + oro),
//   DA APPROVARE (docs/audit/REPORT-IMPOSTAZIONI-L10N.md).
// Se un colore non va bene: cambiarlo qui, vale per tutta l'app.
// Nota: dialogSurface, panelSurface, diceStage, diceDialog e navBar nello scuro sono
// 5 superfici quasi uguali tenute separate per non cambiare l'aspetto: unificarle è
// una proposta della tabella di coerenza (tappa Uniformità).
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
    required this.navBar,
    required this.navActive,
    required this.dialogSurface,
    required this.panelSurface,
    required this.diceStage,
    required this.diceDialog,
    required this.scrim,
    required this.shadow,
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
  final Color navBar; // barra in basso
  final Color navActive; // voce attiva della barra
  final Color dialogSurface; // dialogo di uscita
  final Color panelSurface; // riquadro verifica email
  final Color diceStage; // sfondo del carosello dei dadi
  final Color diceDialog; // dialogo del test dei dadi
  final Color scrim; // velo scuro sopra un elemento (dado bloccato)
  final Color shadow;

  /// Scuro: valori identici a quelli scritti a mano fino alla v0.6.0.
  static const dark = AtlasPalette(
    background: AtlasColors.background,
    backgroundSecondary: AtlasColors.backgroundSecondary,
    surface: AtlasColors.card,
    border: AtlasColors.border,
    primary: AtlasColors.primary,
    onPrimary: Colors.white,
    textPrimary: Colors.white,
    textSecondary: Colors.white70,
    textMuted: Colors.white54,
    textFaint: Colors.white24,
    error: Colors.redAccent,
    errorBase: Colors.red,
    errorStrong: Color(0xFFD32F2F), // Colors.red.shade700
    success: AtlasColors.success,
    gold: Color(0xFFD4AF37),
    warning: Colors.amber,
    navBar: Color(0xFF1B1F2A),
    navActive: Colors.lightBlueAccent,
    dialogSurface: Color(0xFF1B1A28),
    panelSurface: Color(0xFF1C1E26),
    diceStage: Color(0xFF08111F),
    diceDialog: Color(0xFF111827),
    scrim: Colors.black45,
    shadow: Colors.black,
  );

  /// Chiaro: PROPOSTA da approvare (ghiaccio, blu Atlas scurito per il contrasto,
  /// oro scurito per leggersi sul bianco).
  static const light = AtlasPalette(
    background: Color(0xFFF3F7FB),
    backgroundSecondary: Color(0xFFDDEAF6),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFC7D5E3),
    primary: Color(0xFF1E6FB8),
    onPrimary: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF0B1B2E),
    textSecondary: Color(0xFF34475C),
    textMuted: Color(0xFF5D6F82),
    textFaint: Color(0xFFB8C6D4),
    error: Color(0xFFB3261E),
    errorBase: Color(0xFFB3261E),
    errorStrong: Color(0xFFB3261E),
    success: Color(0xFF2E7D4F),
    gold: Color(0xFF8C6A10), // contrasto 5,0 sul bianco
    warning: Color(0xFFA86B00),
    navBar: Color(0xFFFFFFFF),
    navActive: Color(0xFF1E6FB8),
    dialogSurface: Color(0xFFFFFFFF),
    panelSurface: Color(0xFFFFFFFF),
    diceStage: Color(0xFFE8F0F8),
    diceDialog: Color(0xFFFFFFFF),
    scrim: Color(0x33000000),
    shadow: Color(0xFF7A8796),
  );

  @override
  AtlasPalette copyWith() => this;

  @override
  AtlasPalette lerp(ThemeExtension<AtlasPalette>? other, double t) =>
      t < 0.5 ? this : (other as AtlasPalette? ?? this);
}

/// Scorciatoia: context.atlas.primary, context.atlas.textPrimary, ...
extension AtlasPaletteContext on BuildContext {
  AtlasPalette get atlas =>
      Theme.of(this).extension<AtlasPalette>() ?? AtlasPalette.dark;
}
