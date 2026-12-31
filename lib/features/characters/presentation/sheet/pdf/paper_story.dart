// SCHEDA IN PDF — foglio 2, aspetto e storia come la scheda di carta 2014 (regola 9 dei disegni):
// ritratto, storia, alleati, e righe vuote per altri privilegi e per il tesoro.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import 'paper_head.dart';
import 'paper_parts.dart';
import 'sheet_paper_data.dart';

class PaperStory extends StatelessWidget {
  const PaperStory({super.key, required this.data, required this.colors, this.portrait});

  final SheetPaperData data;
  final AtlasPaperColors colors;
  final ImageProvider? portrait;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, s = data.story;
    const gap = SizedBox(width: paperGap, height: paperGap);
    Widget box(String label, String text, {bool gold = false}) =>
        PaperBox(colors: colors, label: label, gold: gold, fill: true, child: PaperFill(colors: colors, text: TextSpan(text: text)));
    final looks = s['appearance'] ?? '';
    return Column(children: [
      PaperHead(colors: colors, name: data.name, fields: [for (final id in ['age', 'height', 'weight', 'eyes', 'skin', 'hair']) (s[id] ?? '', l10n.creationStoryLabel(id))]),
      gap,
      Expanded(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 262,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: 350,
                child: portrait == null
                    ? box(l10n.creationStoryLabel('appearance'), looks, gold: true)
                    : PaperBox(
                        colors: colors,
                        label: l10n.creationStoryLabel('appearance'),
                        gold: true,
                        fill: true,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Expanded(flex: 7, child: Image(image: portrait!, fit: BoxFit.contain, gaplessPlayback: true, errorBuilder: (_, _, _) => PaperLines(colors: colors))),
                          if (looks.isNotEmpty) Expanded(flex: 3, child: PaperFill(colors: colors, text: TextSpan(text: looks))),
                        ]),
                      ),
              ),
              gap,
              Expanded(child: box(l10n.creationStoryLabel('backstory'), s['backstory'] ?? '')),
            ]),
          ),
          gap,
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: box(l10n.creationStoryLabel('allies'), s['allies'] ?? '')),
              gap,
              Expanded(child: box(l10n.pdfMoreFeatures, '')),
              gap,
              Expanded(child: box(l10n.pdfTreasure, '')),
            ]),
          ),
        ]),
      ),
    ]);
  }
}
