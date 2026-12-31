// SCHEDA IN PDF — i fogli scelti, in ordine e numerati (31/12/2026). Gli stessi widget sono
// l'anteprima e ciò che finisce nel file (pdf_export.dart).
import 'package:flutter/widgets.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import 'paper_bag.dart';
import 'paper_main.dart';
import 'paper_parts.dart';
import 'paper_spells.dart';
import 'paper_story.dart';
import 'pdf_options.dart';
import 'sheet_paper_data.dart';

/// (titolo sotto l'anteprima, foglio).
List<(String, Widget)> pdfSheets(BuildContext context, SheetPaperData d, PdfOptions o, {ImageProvider? portrait}) {
  final l10n = context.l10n, colors = o.color ? AtlasPaperColors.color : AtlasPaperColors.mono;
  final bags = (d.items.length / bagRowsPerSheet).ceil().clamp(1, 100);
  final pages = [
    if (o.parts.contains(PdfPart.sheet)) (PdfPart.sheet, PaperMain(data: d, colors: colors)),
    if (o.parts.contains(PdfPart.story)) (PdfPart.story, PaperStory(data: d, colors: colors, portrait: portrait)),
    if (o.parts.contains(PdfPart.spells))
      for (var i = 0; i < d.spells.sheets; i++) (PdfPart.spells, PaperSpellSheet(data: d, colors: colors, sheet: i, blank: o.parts.contains(PdfPart.blank))),
    if (o.parts.contains(PdfPart.bag))
      for (var i = 0; i < bags; i++) (PdfPart.bag, PaperBag(data: d, colors: colors, rows: d.items.skip(i * bagRowsPerSheet).take(bagRowsPerSheet).toList())),
  ];
  return [for (final (i, (part, page)) in pages.indexed) ('${i + 1}. ${l10n.pdfSheetName(part.name)}', PaperSheet(colors: colors, number: i + 1, child: page))];
}
