// SCHEDA IN PDF — la testata di ogni foglio (31/12/2026): simbolo di Atlas, nome e sei dati.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/brand/atlas_emblem_painter.dart';
import 'paper_parts.dart';

class PaperHead extends StatelessWidget {
  const PaperHead({super.key, required this.colors, required this.name, required this.fields});

  final AtlasPaperColors colors;
  final String name;

  /// (valore, etichetta), tre per riga.
  final List<(String, String)> fields;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 100,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            width: 262,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.box,
              border: Border.all(color: colors.accent, width: 2),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(8), bottomLeft: Radius.circular(8), bottomRight: Radius.circular(28)),
            ),
            child: Row(children: [
              CustomPaint(size: const Size.square(52), painter: AtlasEmblemPainter(look: AtlasEmblemLook.logo, line: colors.main, lantern: colors.ink, flameColor: colors.accent)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, maxLines: 3, overflow: TextOverflow.ellipsis, style: AtlasText.sectionTitle.withTitleFont(context).copyWith(fontSize: name.length > 26 ? 13 : name.length > 16 ? 16 : 22, height: 1.15, color: colors.ink)),
                  Text(context.l10n.pdfName, style: TextStyle(fontSize: paperSmall, fontWeight: FontWeight.bold, color: colors.accent)),
                ]),
              ),
            ]),
          ),
          const SizedBox(width: paperGap),
          Expanded(
            child: PaperBox(
              colors: colors,
              fill: true,
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                for (var r = 0; r < fields.length; r += 3)
                  Row(children: [
                    for (var i = r; i < r + 3 && i < fields.length; i++) ...[
                      if (i > r) const SizedBox(width: 14),
                      Expanded(child: PaperField(colors: colors, value: fields[i].$1, label: fields[i].$2)),
                    ],
                  ]),
              ]),
            ),
          ),
        ]),
      );
}
