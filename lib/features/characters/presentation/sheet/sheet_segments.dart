// SCHEDA — scelta fra due o tre viste affiancate (disegni: Preparati / Nel libro / Tutti,
// 30/12/2026): riquadri uguali, quello scelto in oro come la linguetta aperta.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import 'sheet_colors.dart';

class SheetSegments extends StatelessWidget {
  const SheetSegments({super.key, required this.options, required this.selected, required this.onChanged, required this.keyPrefix});

  /// (codice, testo).
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onChanged;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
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
}
