// Singola voce della navigazione: icona + nome, voce attiva evidenziata.
// [horizontal] = icona e nome sulla stessa riga (barra laterale del computer);
// altrimenti nome sotto l'icona (barra in basso e barra laterale del tablet).
// Area toccabile sempre di almeno 48 px (AtlasLayout.minTouchTarget).
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_selection.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../icons/atlas_icon.dart';

class AtlasNavItem extends StatelessWidget {
  const AtlasNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.horizontal = false,
    this.highlight = false,
  });

  /// Costante di AtlasIcons (icona del proprietario).
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool horizontal;

  /// Sfondo colorato sulla voce attiva (barra laterale).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.atlas.navActive : context.atlas.textMuted;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (horizontal ? AtlasText.subtitle : AtlasText.caption).copyWith(color: color),
    );
    final content = horizontal
        ? Row(children: [
            AtlasIcon(icon, color: color),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(child: text),
          ])
        : Column(mainAxisSize: MainAxisSize.min, children: [
            AtlasIcon(icon, color: color),
            const SizedBox(height: AtlasSpacing.xs),
            // Nome lungo o testo grande (130%): si rimpicciolisce invece di tagliarsi.
            FittedBox(fit: BoxFit.scaleDown, child: text),
          ]);
    final radius = BorderRadius.circular(AtlasRadius.md);
    return Semantics(
      selected: selected,
      button: true,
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
