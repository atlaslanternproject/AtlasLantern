// SCHEDA — i riquadri dei numeri (disegni 04_taverna, 30/12/2026):
// - [SheetTile]: un valore grande e il suo nome; [gold] = in evidenza (Competenza, caratteristica
//   primaria); [small] = una seconda riga piccola (il punteggio). Il tocco apre il "Perché?";
// - [SheetTileRow]: riquadri uguali in fila; se diventano più stretti di [min] vanno a capo in
//   righe piene (schermo di 320 px o testo grande): così niente è tagliato.
import 'package:flutter/material.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import 'sheet_colors.dart';

class SheetTile extends StatelessWidget {
  const SheetTile({super.key, required this.value, required this.label, required this.spoken, this.small, this.icon, this.gold = false, this.labelFirst = false, this.large = false, this.valueColor, this.smallColor, this.inline = false, this.onTap});

  /// '' = niente numero, solo icona e nome (Ispirazione).
  final String value;
  final String label;

  /// Per il lettore di schermo: "Classe Armatura: 14".
  final String spoken;
  final String? small;
  final Widget? icon;
  final bool gold;
  final bool labelFirst;

  /// Numero più grande (i punti ferita accanto al ritratto).
  final bool large;

  /// Colore del valore (null = quello normale del riquadro).
  final Color? valueColor;
  final Color? smallColor;

  /// Icona e nome a sinistra, valore a destra, su una riga (Competenza e Ispirazione sul computer).
  final bool inline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    Widget line(String text, TextStyle style) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, style: style));
    final name = line(label, AtlasText.subtitle.copyWith(color: gold && !labelFirst ? sheetGoldText(p) : p.textSecondary, height: 1.2, fontWeight: labelFirst ? FontWeight.bold : null));
    final number = line(value, (large ? AtlasText.pageTitle : AtlasText.sectionTitle).copyWith(color: valueColor ?? (gold ? sheetGoldText(p) : p.textPrimary), height: 1.2));
    return Semantics(
      button: onTap != null,
      label: spoken,
      excludeSemantics: true,
      child: Material(
        color: gold ? sheetGoldFill(p) : p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: gold ? p.gold : p.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm, horizontal: AtlasSpacing.xs),
              child: inline
                  ? Row(children: [
                      const SizedBox(width: AtlasSpacing.sm),
                      if (icon != null) ...[IconTheme(data: IconThemeData(color: gold ? sheetGoldText(p) : p.primary, size: 22), child: icon!), const SizedBox(width: AtlasSpacing.sm)],
                      Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: name)),
                      if (value.isNotEmpty) number,
                      const SizedBox(width: AtlasSpacing.sm),
                    ])
                  : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) IconTheme(data: IconThemeData(color: p.primary, size: 22), child: icon!),
                if (labelFirst) name,
                if (value.isNotEmpty) number,
                if (!labelFirst) name,
                if (small != null) line(small!, AtlasText.subtitle.copyWith(color: smallColor ?? p.textSecondary, height: 1.2)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class SheetTileRow extends StatelessWidget {
  const SheetTileRow({super.key, required this.children, this.columns, this.min = AtlasLayout.minTouchTarget});

  final List<Widget> children;

  /// Quanti per riga se c'è posto (null = tutti).
  final int? columns;

  /// Larghezza minima di un riquadro, con il testo normale.
  final double min;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        const gap = AtlasSpacing.sm;
        final need = min * MediaQuery.textScalerOf(context).scale(1);
        var n = columns ?? children.length;
        // Solo divisori esatti: 6 → 3 → 2 → 1, 4 → 2 → 1. Mai un riquadro da solo.
        while (n > 1 && ((c.maxWidth - gap * (n - 1)) / n < need || children.length % n != 0)) {
          n--;
        }
        return Column(children: [
          for (var i = 0; i < children.length; i += n) ...[
            if (i > 0) const SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var k = i; k < i + n; k++) ...[if (k > i) const SizedBox(width: gap), Expanded(child: children[k])],
              ]),
            ),
          ],
        ]);
      });
}
