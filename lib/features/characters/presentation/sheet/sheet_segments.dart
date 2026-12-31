// SCHEDA — scelta fra due o tre viste affiancate (disegni: Preparati / Nel libro / Tutti,
// 30/12/2026): riquadri uguali, quello scelto in oro come la linguetta aperta. [pill] = un pulsante
// unico arrotondato con la parte scelta piena d'oro (Esplora / Battaglia, 31/12/2026).
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import 'sheet_colors.dart';

class SheetSegments extends StatelessWidget {
  const SheetSegments({super.key, required this.options, required this.selected, required this.onChanged, required this.keyPrefix, this.pill = false});

  /// (codice, testo).
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onChanged;
  final String keyPrefix;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    if (pill) return _pill(context);
    return Row(children: [
      for (final (i, (code, text)) in options.indexed) ...[
        if (i > 0) const SizedBox(width: AtlasSpacing.sm),
        Expanded(
          child: Semantics(
            button: true,
            selected: code == selected,
            child: Material(
              color: code == selected ? sheetGoldFill(p) : p.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: code == selected ? p.gold : p.border)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('$keyPrefix-$code'),
                onTap: () => onChanged(code),
                child: SizedBox(
                  height: AtlasLayout.minTouchTarget,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(text, style: AtlasText.body.copyWith(color: code == selected ? sheetGoldText(p) : p.textPrimary, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ]);
  }

  Widget _pill(BuildContext context) {
    final p = context.atlas;
    final radius = BorderRadius.circular(AtlasRadius.lg);
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: p.border)),
      clipBehavior: Clip.antiAlias,
      child: Row(children: [
        for (final (code, text) in options)
          Expanded(
            child: Semantics(
              button: true,
              selected: code == selected,
              child: InkWell(
                key: Key('$keyPrefix-$code'),
                onTap: () => onChanged(code),
                child: Container(
                  height: AtlasLayout.minTouchTarget,
                  margin: const EdgeInsets.all(AtlasSpacing.xs / 2),
                  padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.xs),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: radius, color: code == selected ? p.gold : null),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(text, style: AtlasText.body.copyWith(color: code == selected ? p.readableOn(p.gold) : p.textPrimary, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
