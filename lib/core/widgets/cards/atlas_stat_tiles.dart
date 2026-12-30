// Riquadri affiancati con un valore grande e la sua etichetta (CA, PF, Velocità…), UNICI
// (30/12/2026, segnalazione dal telefono: "modificatore" si spezzava a metà in tre colonne).
// Un valore resta nella fila solo se ci sta in due righe senza spezzare parole, con il testo
// ingrandito compreso; se no va sotto, in un riquadro a tutta larghezza: etichetta sopra, testo
// normale a sinistra. Si misura il testo, nessun elenco di voci. I riquadri di una fila sono alti uguali.
// Se un valore va a capo male: cambiare _maxLines o il margine interno (_padding).
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import 'atlas_card.dart';

const int _maxLines = 2;

class AtlasStatTiles extends StatelessWidget {
  const AtlasStatTiles({super.key, required this.tiles});

  final List<({String value, String label})> tiles;

  /// Margine interno: più piccolo sul telefono.
  static EdgeInsets _padding(BuildContext context) =>
      EdgeInsets.all(AtlasLayout.formFactor(MediaQuery.sizeOf(context).width) == AtlasFormFactor.phone ? AtlasSpacing.sm : AtlasSpacing.lg);

  /// [text] sta in [width] senza spezzare parole e in [_maxLines] righe?
  static bool _fits(BuildContext context, String text, TextStyle style, double width) {
    TextPainter painter(String s) => TextPainter(
          text: TextSpan(text: s, style: DefaultTextStyle.of(context).style.merge(style)),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.localeOf(context),
        );
    for (final word in text.split(RegExp(r'\s+|(?<=-)'))) {
      final p = painter(word)..layout();
      final w = p.width;
      p.dispose();
      if (w > width) return false;
    }
    final p = painter(text)..layout(maxWidth: width);
    final lines = p.computeLineMetrics().length;
    p.dispose();
    return lines <= _maxLines;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final value = AtlasText.sectionTitle.copyWith(color: p.textPrimary);
    final label = AtlasText.body.copyWith(color: p.textMuted);
    final padding = _padding(context);
    return LayoutBuilder(builder: (context, c) {
      const gap = AtlasSpacing.sm;
      // Si toglie dalla fila il valore più lungo che non ci sta, poi si riprova: gli altri hanno più posto.
      final row = [...tiles];
      while (row.length > 1) {
        // 2 = bordo del riquadro, 1 = arrotondamenti.
        final inner = (c.maxWidth - gap * (row.length - 1)) / row.length - padding.horizontal - 3;
        final out = [for (final t in row) if (!_fits(context, t.value, value, inner) || !_fits(context, t.label, label, inner)) t]
          ..sort((a, b) => b.value.length.compareTo(a.value.length));
        if (out.isEmpty) break;
        row.remove(out.first);
      }
      // Uno solo non fa una fila.
      if (row.length == 1 && tiles.length > 1) row.clear();
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (row.isNotEmpty)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (i, t) in row.indexed) ...[
                if (i > 0) const SizedBox(width: gap),
                Expanded(
                  child: AtlasCard(
                    padding: padding,
                    child: Column(children: [
                      Text(t.value, textAlign: TextAlign.center, style: value),
                      Text(t.label, textAlign: TextAlign.center, style: label),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        for (final t in tiles)
          if (!row.contains(t)) ...[
            if (row.isNotEmpty || t != tiles.first) const SizedBox(height: gap),
            AtlasCard(
              padding: padding,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.label, style: label),
                Text(t.value, style: AtlasText.body.copyWith(color: p.textPrimary)),
              ]),
            ),
          ],
      ]);
    });
  }
}
