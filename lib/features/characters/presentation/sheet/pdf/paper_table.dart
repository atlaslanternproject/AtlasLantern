// SCHEDA IN PDF — tabella a righe alternate, tutte alte uguali; le righe che avanzano restano vuote
// per scrivere a mano. Un testo troppo lungo si rimpicciolisce nella sua colonna.
import 'package:flutter/material.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import '../../../../../core/theme/atlas_paper_text.dart';
import 'paper_parts.dart';

class PaperTable extends StatelessWidget {
  const PaperTable({super.key, required this.colors, required this.columns, required this.rows, required this.count, this.strongAfter = const {}});

  final AtlasPaperColors colors;

  /// (titolo, larghezza o 0 = quella che resta, grassetto).
  final List<(String, double, bool)> columns;
  final List<List<String>> rows;

  /// Righe del foglio, comprese quelle vuote.
  final int count;

  /// Dopo queste righe la linea è marcata (cambio di livello).
  final Set<int> strongAfter;

  @override
  Widget build(BuildContext context) {
    Widget line(List<String> cells, {required bool head, required int index}) => Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: !head && index.isOdd ? colors.band : null,
              border: Border(bottom: BorderSide(color: head || strongAfter.contains(index) ? colors.main : colors.line, width: head || strongAfter.contains(index) ? 1.2 : 1)),
            ),
            child: Row(children: [
              for (final (i, (_, width, bold)) in columns.indexed)
                _cell(width, i < cells.length ? cells[i] : '', (head ? AtlasPaperText.smallStrong : bold ? AtlasPaperText.rowStrong : AtlasPaperText.row).copyWith(color: head ? colors.main : colors.ink)),
            ]),
          ),
        );
    return Column(children: [
      line([for (final c in columns) c.$1], head: true, index: -1),
      for (var i = 0; i < count; i++) line(i < rows.length ? rows[i] : const [], head: false, index: i),
    ]);
  }

  Widget _cell(double width, String text, TextStyle style) {
    final child = Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: text == paperMark ? PaperDot(colors: colors, on: true, diamond: true, size: 7) : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(text, maxLines: 1, style: style)),
      ),
    );
    return width == 0 ? Expanded(child: child) : SizedBox(width: width, child: child);
  }
}

/// Cella con un rombo pieno (concentrazione, rituale).
const String paperMark = '\u25C6';
