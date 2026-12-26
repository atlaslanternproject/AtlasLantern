// TABELLE — componente UNICO per ogni tabella dell'app (24/12/2026): testi delle voci del
// compendio (Biblioteca, Revisione, ospiti) e, dopo, le tabelle delle classi.
// - Intestazione in evidenza (sfondo con l'accento, grassetto), righe separate da una
//   linea e a fasce alterne, testo che va a capo nelle celle, grassetto rispettato.
// - La vista si sceglie dallo spazio e dalla grandezza del testo (atlas_table_layout.dart):
//   colonne intere, scorrimento laterale con la prima colonna ferma, o riquadri.
// - Lettore di schermo: ogni cella si legge con la sua intestazione ("Durata: 1 ora").
// Colori, angoli e spazi dai token del tema. Se le righe si disallineano nello
// scorrimento: guardare _heights (misura le celle come le disegna _cell).
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import 'atlas_table_cards.dart';
import 'atlas_table_layout.dart';

/// Testo di una cella come spazi; di base con il **grassetto** delle sorgenti.
typedef AtlasCellSpans = List<InlineSpan> Function(String text, TextStyle bold);

List<InlineSpan> _boldMarks(String text, TextStyle bold) {
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty) TextSpan(text: parts[i], style: i.isOdd ? bold : null),
  ];
}

class AtlasTable extends StatefulWidget {
  const AtlasTable({super.key, required this.header, required this.rows, this.cellSpans = _boldMarks});

  final List<String> header;
  final List<List<String>> rows;
  final AtlasCellSpans cellSpans;

  /// Testo semplice di una cella (senza "**"), per misure e lettore di schermo.
  static String plain(String t) => t.replaceAll('**', '');

  @override
  State<AtlasTable> createState() => _AtlasTableState();
}

class _AtlasTableState extends State<AtlasTable> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  String _at(List<String> r, int c) => c < r.length ? r[c] : '';

  @override
  Widget build(BuildContext context) {
    final a = context.atlas;
    // Stesso carattere del testo disegnato (anche Lexend dell'alta leggibilità): misure giuste.
    final body = DefaultTextStyle.of(context).style.merge(AtlasText.body.copyWith(color: a.textPrimary));
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final scaler = MediaQuery.textScalerOf(context);
    final h = widget.header;
    return LayoutBuilder(builder: (context, box) {
      final lay = layoutTable(
        header: h,
        rows: [for (final r in widget.rows) [for (final c in r) AtlasTable.plain(c)]],
        available: box.maxWidth - 3, // il bordo esterno e un margine contro gli arrotondamenti
        body: body, bold: bold, scaler: scaler,
      );
      if (lay.mode == AtlasTableMode.cards) {
        return AtlasTableCards(header: h, rows: widget.rows, cellSpans: widget.cellSpans, body: body, bold: bold);
      }
      // Riga 0 = intestazione; poi le righe della tabella.
      final cells = [
        [for (final t in h) TextSpan(text: t, style: bold)],
        for (final r in widget.rows) [for (var c = 0; c < h.length; c++) TextSpan(style: body, children: widget.cellSpans(_at(r, c), bold))],
      ];
      String label(int row, int c) =>
          row == 0 ? h[c] : '${h[c]}: ${AtlasTable.plain(_at(widget.rows[row - 1], c))}';
      final heights = _heights(cells, lay.widths, scaler);
      Widget column(int from, int to) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var r = 0; r < cells.length; r++)
              Container(
                height: heights[r],
                decoration: BoxDecoration(
                  color: r == 0 ? a.primary.withValues(alpha: .16) : (r.isEven ? a.textFaint.withValues(alpha: .08) : null),
                  border: r == 0 ? null : Border(top: BorderSide(color: a.border)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var c = from; c < to; c++)
                    Semantics(
                      header: r == 0,
                      label: label(r, c),
                      excludeSemantics: true,
                      child: SizedBox(width: lay.widths[c], child: _cell(cells[r][c])),
                    ),
                ]),
              ),
          ]);
      final Widget content = lay.mode == AtlasTableMode.fit
          ? column(0, h.length)
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Prima colonna ferma, con una linea d'accento a destra.
              DecoratedBox(
                decoration: BoxDecoration(border: Border(right: BorderSide(color: a.primary))),
                child: column(0, 1),
              ),
              Expanded(
                child: Scrollbar(
                  controller: _scroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                    child: column(1, h.length),
                  ),
                ),
              ),
            ]);
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AtlasRadius.sm),
          border: Border.all(color: a.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    });
  }

  /// Altezza di ogni riga: la cella più alta, misurata come la disegna [_cell].
  List<double> _heights(List<List<TextSpan>> cells, List<double> widths, TextScaler scaler) {
    double height(TextSpan s, double w) {
      final p = TextPainter(text: s, textDirection: TextDirection.ltr, textScaler: scaler)
        ..layout(maxWidth: w - 2 * atlasTableCellPadding);
      final v = p.height;
      p.dispose();
      return v;
    }

    return [
      for (final row in cells)
        [for (var c = 0; c < row.length; c++) height(row[c], widths[c])].fold<double>(0, (m, v) => v > m ? v : m) +
            2 * AtlasSpacing.sm +
            1,
    ];
  }

  Widget _cell(TextSpan span) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: atlasTableCellPadding, vertical: AtlasSpacing.sm),
        child: Text.rich(span),
      );
}
