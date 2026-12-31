// SCHEDA IN PDF — il foglio degli incantesimi (disegno "pdf-incantesimi", 31/12/2026): numeri per
// caratteristica, slot di TUTTI i 9 livelli da aggiornare a matita (regola 11), tabella e legenda.
// [sheet] 0 = il primo; se gli incantesimi sono tanti continuano sui fogli dopo.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../rules/rules.dart';
import '../../../domain/sheet/sheet_casting.dart';
import 'paper_head.dart';
import 'paper_parts.dart';
import 'paper_spell_rows.dart';
import 'paper_table.dart';
import 'sheet_paper_data.dart';

/// Rombi da segnare per livello: il massimo che una classe può avere.
const List<int> _marks = [4, 3, 3, 3, 3, 2, 2, 1, 1];

class PaperSpellSheet extends StatelessWidget {
  const PaperSpellSheet({super.key, required this.data, required this.colors, required this.sheet, required this.blank});

  final SheetPaperData data;
  final AtlasPaperColors colors;
  final int sheet;

  /// Lascia le righe vuote per scrivere incantesimi nuovi.
  final bool blank;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, s = data.spells, first = sheet == 0;
    const gap = SizedBox(width: paperGap, height: paperGap);
    final per = first ? spellRowsFirst : spellRowsNext, from = first ? 0 : spellRowsFirst + (sheet - 1) * spellRowsNext;
    final rows = s.rows.skip(from).take(per).toList();
    final normal = s.slots.where((x) => !x.pact).firstOrNull, pact = s.slots.where((x) => x.pact).firstOrNull;
    final table = PaperTable(
      colors: colors,
      count: per,
      strongAfter: {for (final i in s.strongAfter) i - from},
      columns: [
        (l10n.pdfColLevel, 26, false), (l10n.pdfWeaponName, 178, true), (l10n.pdfColTime, 66, false), (l10n.compRange, 60, false), (l10n.pdfColRoll, 48, true),
        (l10n.pdfColEffect, 0, false), ('C', 18, false), ('R', 18, false), (l10n.pdfColComponents, 42, false), (l10n.pdfColSource, 96, false),
      ],
      rows: rows,
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PaperHead(colors: colors, name: data.name, fields: [
        (data.classes, l10n.pdfClass),
        ('', l10n.pdfConcentration),
        (data.player, l10n.pdfPlayer),
        ('${s.count}', l10n.pdfReadySpells),
        ('', l10n.pdfFamiliar),
        (s.ritual ? l10n.compYes : '', l10n.pdfRituals),
      ]),
      gap,
      if (first) ...[
        SizedBox(
          height: 98,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, c) in s.castings.take(3).indexed) ...[if (i > 0) gap, Expanded(child: _casting(context, c))],
            if (pact != null) ...[gap, Expanded(child: _pact(context, pact))],
          ]),
        ),
        gap,
        PaperBox(
          colors: colors,
          gold: true,
          label: l10n.pdfSlots,
          child: Row(children: [
            for (final (i, n) in _marks.indexed)
              Expanded(
                flex: n + 2,
                child: Container(
                  decoration: BoxDecoration(border: Border(left: i == 0 ? BorderSide.none : BorderSide(color: colors.line))),
                  child: Column(children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Row(children: [Text('${i + 1}º ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), _square(normal != null && i < normal.counts.length && normal.counts[i] > 0 ? '${normal.counts[i]}' : '')])),
                    FittedBox(fit: BoxFit.scaleDown, child: Row(children: [for (var k = 0; k < n; k++) PaperDot(colors: colors, diamond: true, size: 11)])),
                  ]),
                ),
              ),
          ]),
        ),
        gap,
      ],
      if (blank || rows.length > per - 3)
        Expanded(child: PaperBox(colors: colors, label: l10n.pdfSpellTable, fill: true, child: table))
      else ...[
        Expanded(
          child: PaperBox(
            colors: colors,
            label: l10n.pdfSpellTable,
            fill: true,
            // Senza righe vuote: stessa altezza di riga, il resto del foglio resta bianco.
            child: LayoutBuilder(
              builder: (context, c) => Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: c.maxHeight * (rows.length + 1) / (per + 1),
                  child: PaperTable(colors: colors, count: rows.length, strongAfter: table.strongAfter, columns: table.columns, rows: rows),
                ),
              ),
            ),
          ),
        ),
      ],
      if (first) ...[
        gap,
        SizedBox(
          // Libro lungo (Mago): riquadro più alto, le righe della tabella si stringono.
          height: s.bookOnly.length > 200 ? 150 : 82,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: PaperBox(colors: colors, label: l10n.pdfBookOnly, fill: true, child: PaperFill(colors: colors, text: TextSpan(text: s.bookOnly)))),
            gap,
            Expanded(flex: 2, child: PaperBox(colors: colors, label: l10n.pdfLegend, fill: true, child: PaperFill(colors: colors, lines: false, text: TextSpan(text: l10n.pdfLegendText)))),
          ]),
        ),
      ],
    ]);
  }

  Widget _square(String text) => Container(
        width: 30,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: colors.main, width: 1.2), borderRadius: BorderRadius.circular(6)),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, height: 1.1)),
      );

  Widget _casting(BuildContext context, SheetCasting c) {
    final l10n = context.l10n;
    final big = AtlasText.sectionTitle.withTitleFont(context).copyWith(fontSize: 20, height: 1.1, color: colors.ink);
    return PaperBox(
      colors: colors,
      gold: true,
      fill: true,
      label: l10n.ruleAbilityName(c.ability.code),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (final (v, t) in [(signedPlus(abilityModifier(data.scores[c.ability]!)), l10n.pdfModifier), ('${c.dc.value}', l10n.pdfDc), (signedPlus(c.attack.value), l10n.pdfAttack)])
          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(v, style: big), Text(t, style: TextStyle(fontSize: paperSmall, color: colors.muted))]))),
      ]),
    );
  }

  Widget _pact(BuildContext context, SheetSlots p) {
    final l10n = context.l10n, level = p.counts.lastIndexWhere((n) => n > 0);
    return PaperBox(
      colors: colors,
      gold: true,
      fill: true,
      label: l10n.pdfPactSlots,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          for (final (v, t) in [(level < 0 ? '' : '${level + 1}º', l10n.compLevel), (level < 0 ? '' : '${p.counts[level]}', l10n.pdfTotal)])
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Row(children: [_square(v), const SizedBox(width: 4), Text(t, style: TextStyle(fontSize: paperSmall, color: colors.muted))]))),
        ]),
        FittedBox(fit: BoxFit.scaleDown, child: Row(children: [for (var k = 0; k < 4; k++) PaperDot(colors: colors, diamond: true, size: 11)])),
      ]),
    );
  }
}
