// SCHEDA IN PDF — foglio 4, la borsa completa (disegno "pdf", facoltativo): monete e tutti gli
// oggetti con quantità, posto e peso; le righe che avanzano restano vuote.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import 'paper_head.dart';
import 'paper_parts.dart';
import 'paper_table.dart';
import 'sheet_paper_data.dart';

class PaperBag extends StatelessWidget {
  const PaperBag({super.key, required this.data, required this.colors, required this.rows});

  final SheetPaperData data;
  final AtlasPaperColors colors;

  /// Gli oggetti di questo foglio (al massimo [bagRowsPerSheet]).
  final List<PaperItem> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(children: [
      PaperHead(colors: colors, name: data.name, fields: [
        (data.coins, l10n.characterPurse),
        (data.load, l10n.pdfLoad),
        (data.player, l10n.pdfPlayer),
      ]),
      const SizedBox(height: paperGap),
      Expanded(
        child: PaperBox(
          colors: colors,
          label: l10n.pdfEquipment,
          fill: true,
          child: PaperTable(
            colors: colors,
            count: bagRowsPerSheet,
            columns: [(l10n.pdfWeaponName, 300, true), (l10n.pdfQuantity, 60, false), (l10n.pdfPlace, 0, false), (l10n.pdfWeight, 80, false)],
            rows: [for (final r in rows) [r.name, '${r.quantity}', r.place, r.weight]],
          ),
        ),
      ),
    ]);
  }
}
