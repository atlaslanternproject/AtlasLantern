// Card di SCELTA comune (08/12/2026 sera): una tra più opzioni (lingua, tema, stile,
// modalità dei dadi, unità...). Icona facoltativa, titolo, descrizione e spunta; la
// scelta attiva ha il bordo dell'accento, un fondo tinto e (facoltativo) un alone.
// Colori della scelta attiva da atlas_selection.dart: titolo e descrizione si leggono
// (≥ 4,5) in ogni stile e tema. Usata da SettingsOptionTile e DiceModeTile.
// [leading] (29/12/2026, creazione guidata): un disegno al posto dell'icona (es. l'icona di una
// voce del compendio); [enabled] false = si vede ma non si sceglie (più chiara, niente tocco).
// Se cambia l'aspetto delle scelte: cambiarlo qui, vale per tutte le pagine.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_selection.dart';
import '../../theme/atlas_spacing.dart';
import '../common/atlas_hover.dart';

class AtlasChoiceCard extends StatelessWidget {
  const AtlasChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.description,
    this.icon,
    this.glow = 0,
    this.leading,
    this.enabled = true,
  });

  final Widget? leading;
  final bool enabled;

  final String title;
  final String? description;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  /// Intensità dell'alone (0–1) intorno alla scelta attiva; 0 = nessun alone.
  final double glow;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final sel = p.selection;
    final titleColor = selected ? sel.title : p.textPrimary;
    final bodyColor = selected ? sel.body : p.textSecondary;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AtlasRadius.md);
    return Semantics(
      button: true,
      selected: selected,
      label: description == null ? title : '$title. $description',
      excludeSemantics: true,
      child: AtlasHover(
        radius: AtlasRadius.md,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: radius,
            child: Ink(
              padding: const EdgeInsets.all(AtlasSpacing.md),
              decoration: BoxDecoration(
                // Scelta attiva: accento trasparente SOPRA la card (non al posto suo).
                color: selected ? Color.alphaBlend(sel.fill(p), p.surface) : p.surface,
                borderRadius: radius,
                border: Border.all(color: selected ? p.primary : p.border, width: selected ? 2 : 1),
                boxShadow: selected && glow > 0
                    ? [BoxShadow(color: p.primary.withValues(alpha: glow), blurRadius: 18, spreadRadius: 2)]
                    : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget - 2 * AtlasSpacing.md),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      Opacity(opacity: enabled ? 1 : .5, child: leading),
                      const SizedBox(width: AtlasSpacing.md),
                    ] else if (icon != null) ...[
                      Icon(icon, color: titleColor, size: 30),
                      const SizedBox(width: AtlasSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: text.titleMedium?.copyWith(color: enabled ? titleColor : p.textMuted, fontWeight: FontWeight.bold),
                          ),
                          if (description != null) ...[
                            const SizedBox(height: AtlasSpacing.xs),
                            Text(description!, style: text.bodyMedium?.copyWith(color: bodyColor)),
                          ],
                        ],
                      ),
                    ),
                    if (selected) Icon(Icons.check_circle, color: sel.icon),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
