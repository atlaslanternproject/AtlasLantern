// Singola voce della navigazione: icona + nome, voce attiva evidenziata.
// [horizontal] = icona e nome sulla stessa riga (barra laterale del computer);
// altrimenti nome sotto l'icona (barra in basso e barra laterale del tablet).
// Area toccabile sempre di almeno 48 px (AtlasLayout.minTouchTarget).
// Icona del luogo (place_glyphs.dart); il lettore di schermo legge [spoken].
// Sul computer: mano, alone e contorno con Tab (AtlasHover, correzioni del 09/12/2026).
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_selection.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../common/atlas_hover.dart';
import 'place_glyphs.dart';

class AtlasNavItem extends StatelessWidget {
  const AtlasNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.spoken,
    required this.selected,
    required this.onTap,
    this.horizontal = false,
    this.highlight = false,
  });

  final PlaceGlyph icon;
  final String label;

  /// Nome per il lettore di schermo (luogo + funzione).
  final String spoken;
  final bool selected;
  final VoidCallback onTap;
  final bool horizontal;

  /// Sfondo colorato sulla voce attiva (barra laterale).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AtlasRadius.md);
    return AtlasHover(
      radius: AtlasRadius.md,
      scale: 1, // niente ingrandimento: la barra resta ferma
      builder: (context, active) => _build(context, active, radius),
    );
  }

  Widget _build(BuildContext context, bool active, BorderRadius radius) {
    // Al passaggio del mouse la voce spenta si schiarisce.
    final color = selected
        ? context.atlas.navActive
        : active
        ? context.atlas.textPrimary
        : context.atlas.textMuted;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (horizontal ? AtlasText.subtitle : AtlasText.caption).copyWith(color: color),
    );
    final content = horizontal
        ? Row(children: [
            PlaceGlyphIcon(icon, color: color),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(child: text),
          ])
        : Column(mainAxisSize: MainAxisSize.min, children: [
            PlaceGlyphIcon(icon, color: color),
            const SizedBox(height: AtlasSpacing.xs),
            // Nome lungo o testo grande (130%): si rimpicciolisce invece di tagliarsi.
            FittedBox(fit: BoxFit.scaleDown, child: text),
          ]);
    return Semantics(
      selected: selected,
      button: true,
      label: spoken,
      excludeSemantics: true,
      child: Material(
        color: selected && highlight
            ? context.atlas.navHighlight
            : context.atlas.primary.withValues(alpha: 0),
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: horizontal ? AtlasSpacing.sm2 : AtlasSpacing.sm,
                horizontal: horizontal ? AtlasSpacing.sm2 : AtlasSpacing.xs,
              ),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
