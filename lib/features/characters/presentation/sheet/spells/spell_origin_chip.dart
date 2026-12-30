// SCHEDA, MAGIA — l'etichetta colorata della provenienza (disegno "provenienza", 30/12/2026) e la
// fila che filtra: un tocco mostra solo quegli incantesimi, un altro li rimostra tutti.
import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/sheet/sheet_spells.dart';
import 'spell_labels.dart';

class SpellOriginChip extends StatelessWidget {
  const SpellOriginChip({super.key, required this.label, required this.color, this.selected = false});

  final String label;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm, vertical: AtlasSpacing.xs / 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AtlasRadius.lg),
          border: Border.all(color: color, width: selected ? 2 : 1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (selected) ...[Icon(Icons.check, size: 14, color: color), const SizedBox(width: AtlasSpacing.xs)],
          Flexible(child: Text(label, style: AtlasText.subtitle.copyWith(color: color, fontWeight: FontWeight.w600, height: 1.2))),
        ]),
      );
}

class SpellOriginFilter extends StatelessWidget {
  const SpellOriginFilter({super.key, required this.spells, required this.labels, required this.selected, required this.onChanged, this.trailing});

  final SheetSpells spells;
  final SpellLabels labels;
  final SpellOrigin? selected;
  final ValueChanged<SpellOrigin?> onChanged;

  /// In coda alla fila (telefono: "Cosa vuol dire?").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AtlasSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final o in spells.origins)
            Semantics(
              button: true,
              selected: o == selected,
              child: InkWell(
                key: Key('spell-origin-${o.name}'),
                borderRadius: BorderRadius.circular(AtlasRadius.lg),
                onTap: () => onChanged(o == selected ? null : o),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget, minWidth: AtlasLayout.minTouchTarget),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: SpellOriginChip(
                      label: labels.chip([for (final s in spells.all) ...s.sources].firstWhere((x) => x.origin == o)),
                      color: labels.color(o),
                      selected: o == selected,
                    ),
                  ),
                ),
              ),
            ),
          ?trailing,
        ],
      );
}
