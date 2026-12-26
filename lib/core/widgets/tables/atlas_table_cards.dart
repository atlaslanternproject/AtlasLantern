// TABELLE — vista a riquadri di AtlasTable (24/12/2026): quando le colonne non stanno
// nemmeno scorrendo (telefono stretto, testo grande), ogni riga è un riquadro con
// "intestazione: valore" una sotto l'altra. La prima cella fa da titolo del riquadro.
// Il lettore di schermo legge ogni riquadro intero (intestazioni comprese).
// Colori, angoli e spazi dai token del tema.
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';
import 'atlas_table.dart';

class AtlasTableCards extends StatelessWidget {
  const AtlasTableCards({
    super.key,
    required this.header,
    required this.rows,
    required this.cellSpans,
    required this.body,
    required this.bold,
  });

  final List<String> header;
  final List<List<String>> rows;
  final AtlasCellSpans cellSpans;
  final TextStyle body;
  final TextStyle bold;

  @override
  Widget build(BuildContext context) {
    final a = context.atlas;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var r = 0; r < rows.length; r++) ...[
        if (r > 0) const SizedBox(height: AtlasSpacing.sm),
        MergeSemantics(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AtlasRadius.sm),
              border: Border.all(color: a.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var c = 0; c < header.length; c++)
                Container(
                  color: c == 0 ? a.primary.withValues(alpha: .16) : null,
                  padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm, vertical: AtlasSpacing.xs),
                  child: Text.rich(TextSpan(style: body, children: [
                    TextSpan(text: '${header[c]}: ', style: bold),
                    ...cellSpans(c < rows[r].length ? rows[r][c] : '', bold),
                  ])),
                ),
            ]),
          ),
        ),
      ],
    ]);
  }
}
