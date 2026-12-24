// COMPENDIO — testo di una voce con PARAGRAFI e TABELLE VERE (24/12/2026), UNICO per ogni
// scheda che mostra il testo di una voce (EntryView: Biblioteca, Revisione, ospiti).
// Il testo si divide con parseTextBlocks (domain/text_blocks.dart); le tabelle si
// disegnano con il componente comune AtlasTable, mai a mano. Grassetto "**" rispettato.
// Se tra paragrafo e tabella lo spazio è troppo: cambiare _gap.
import 'package:flutter/material.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/tables/atlas_table.dart';
import '../domain/text_blocks.dart';
import 'entry_facts.dart';

/// Spazio tra un paragrafo e una tabella (o tra due tabelle).
const double _gap = AtlasSpacing.sm2;

class EntryText extends StatelessWidget {
  const EntryText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    final blocks = parseTextBlocks(text);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < blocks.length; i++) ...[
        if (i > 0) const SizedBox(height: _gap),
        switch (blocks[i]) {
          TextParagraph(:final text) => Text.rich(TextSpan(style: body, children: boldSpans(text, bold))),
          TextTable(:final header, :final rows) => AtlasTable(header: header, rows: rows),
        },
      ],
    ]);
  }
}
