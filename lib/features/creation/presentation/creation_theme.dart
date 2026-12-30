// CREAZIONE — l'aspetto comune delle sue schermate (disegni 04_taverna, 30/12/2026), SOLO qui: le
// altre pagine dell'app restano com'erano.
// - [CreationTheme]: pulsanti con angoli 14 e scritte da 18; quelli secondari sono pieni;
// - [creationSoft]: il fondo un po' più chiaro di pulsanti secondari, numeri e dati;
// - [CreationCard]: il riquadro dei disegni (angoli 14, margine stretto sul telefono);
// - [creationSmallButton]: pulsanti corti dentro una riga ("Blocca", "Vai").
import 'package:flutter/material.dart';
import '../../../core/theme/atlas_layout.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_radius.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/common/atlas_hover.dart';

/// Quanto accento c'è nel fondo dei pulsanti secondari (se si staccano poco: alzare).
const double _softTint = .10;

Color creationSoft(AtlasPalette p) => Color.alphaBlend(p.primary.withValues(alpha: _softTint), p.surface);

/// Pulsante corto dentro una riga: area da 48, margini stretti e testo normale.
ButtonStyle creationSmallButton(BuildContext context) => OutlinedButton.styleFrom(
      minimumSize: const Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.md),
      textStyle: Theme.of(context).textTheme.labelLarge?.merge(AtlasText.body).copyWith(fontWeight: AtlasText.button.fontWeight),
    );

class CreationTheme extends StatelessWidget {
  const CreationTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context);
    final p = context.atlas;
    final common = ButtonStyle(
      textStyle: WidgetStatePropertyAll(base.textTheme.labelLarge?.merge(AtlasText.button)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md))),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AtlasSpacing.md, vertical: AtlasSpacing.sm)),
    );
    final secondary = common.copyWith(
      backgroundColor: WidgetStatePropertyAll(creationSoft(p)),
      foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.textMuted : p.textPrimary),
      side: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.focused) ? BorderSide(color: p.primary, width: AtlasHoverStyle.focusWidth) : BorderSide(color: p.border),
      ),
    );
    return Theme(
      data: base.copyWith(
        filledButtonTheme: FilledButtonThemeData(style: common.merge(base.filledButtonTheme.style)),
        outlinedButtonTheme: OutlinedButtonThemeData(style: secondary.merge(base.outlinedButtonTheme.style)),
      ),
      child: child,
    );
  }
}

class CreationCard extends StatelessWidget {
  const CreationCard({super.key, required this.child, this.gold = false});

  final Widget child;

  /// Bordo oro (la proposta del Casuale).
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return Container(
      padding: EdgeInsets.all(AtlasLayout.isPhone(context) ? AtlasSpacing.sm2 : AtlasSpacing.md),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        border: Border.all(color: gold ? p.gold : p.border),
      ),
      child: child,
    );
  }
}
