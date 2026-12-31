// SCHEDA IN PDF — foglio 1, la scheda principale (disegno "pdf-pagina1", 31/12/2026). Numeri e testi
// arrivano già pronti da sheet_paper_data.dart: qui solo la disposizione. Niente incantesimi tra le
// armi (regola 11 dei disegni). PF attuali, dadi e tiri contro la morte restano da scrivere a mano.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import '../../../../../core/theme/atlas_paper_text.dart';
import '../../../../../rules/rules.dart';
import 'paper_abilities.dart';
import 'paper_head.dart';
import 'paper_parts.dart';
import 'sheet_paper_data.dart';

class PaperMain extends StatelessWidget {
  const PaperMain({super.key, required this.data, required this.colors});

  final SheetPaperData data;
  final AtlasPaperColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n, d = data;
    const gap = SizedBox(width: paperGap, height: paperGap);
    Widget ability(Ast a) => PaperAbility(colors: colors, ability: a, score: d.scores[a]!, sheet: d.skills, skillName: d.skillName);
    Widget text(String label, InlineSpan t, {bool gold = false, double? height}) =>
        PaperBox(colors: colors, label: label, gold: gold, fill: true, height: height, child: PaperFill(colors: colors, text: t));
    Widget story(String id) => text(l10n.creationStoryLabel(id), TextSpan(text: d.story[id] ?? ''), gold: true, height: 112);
    Widget marks(String label) => Row(children: [
          Expanded(child: Text(label, style: AtlasPaperText.small)),
          for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.only(left: 3), child: PaperDot(colors: colors, size: 11)),
        ]);
    Widget column(List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, w) in children.indexed) ...[if (i > 0) gap, w],
        ]);
    return Column(children: [
      PaperHead(colors: colors, name: d.name, fields: [
        (d.classes, l10n.pdfClass),
        (d.background, l10n.pdfBackground),
        (d.player, l10n.pdfPlayer),
        (d.species, l10n.pdfSpecies),
        (d.alignment, l10n.creationStoryLabel('alignment')),
        ('', l10n.pdfXp),
      ]),
      gap,
      Expanded(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 138,
            child: column([
              PaperNumber(colors: colors, value: d.proficiency, label: l10n.pdfProficiency),
              ability(Ast.str),
              ability(Ast.dex),
              ability(Ast.con),
              PaperBox(
                colors: colors,
                label: l10n.playInspiration,
                child: Center(child: Container(width: 32, height: 32, decoration: BoxDecoration(border: Border.all(color: colors.main, width: 1.2), borderRadius: BorderRadius.circular(8)))),
              ),
              PaperNumber(colors: colors, value: '${d.skills.passivePerception.value}', label: l10n.sheetPassivePerception),
            ]),
          ),
          gap,
          SizedBox(width: 138, child: column([ability(Ast.int_), ability(Ast.wis), ability(Ast.cha)])),
          gap,
          Expanded(
            flex: 55,
            child: column([
              Row(children: [
                for (final (i, id) in ['ac', 'initiative', 'speed'].indexed) ...[
                  if (i > 0) gap,
                  Expanded(child: PaperNumber(colors: colors, value: d.numbers[id] ?? '', label: l10n.creationNumber(id))),
                ],
              ]),
              PaperBox(colors: colors, label: l10n.pdfHp, fill: true, height: 88, child: Text(l10n.pdfHpMax(d.numbers['hp'] ?? '…'))),
              PaperBox(colors: colors, label: l10n.pdfHpTemp, fill: true, height: 60, child: const SizedBox()),
              SizedBox(
                height: 88,
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: PaperBox(colors: colors, label: l10n.playHitDice, fill: true, child: Text(d.hitDice, style: AtlasPaperText.field))),
                  gap,
                  Expanded(
                    child: PaperBox(colors: colors, label: l10n.pdfDeath, fill: true, child: Column(children: [marks(l10n.playDeathOk), const SizedBox(height: 4), marks(l10n.playDeathFail)])),
                  ),
                ]),
              ),
              PaperBox(colors: colors, label: l10n.pdfWeapons, child: _weapons(context)),
              Expanded(child: text(l10n.pdfEquipment, TextSpan(children: [if (d.coins.isNotEmpty) TextSpan(text: '${d.coins}\n', style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: d.equipment)]))),
            ]),
          ),
          gap,
          Expanded(
            flex: 45,
            child: column([
              for (final id in ['personality', 'ideals', 'bonds', 'flaws']) story(id),
              Expanded(
                child: text(l10n.pdfFeatures, TextSpan(children: [
                  for (final (i, (title, names)) in d.features.indexed) ...[
                    if (i > 0) const TextSpan(text: '\n'),
                    TextSpan(text: title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const TextSpan(text: ': ', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: '$names.'),
                  ],
                ])),
              ),
              text(l10n.pdfProficiencies, TextSpan(text: d.training), height: 116),
            ]),
          ),
        ]),
      ),
    ]);
  }

  Widget _weapons(BuildContext context) {
    final l10n = context.l10n;
    const small = AtlasPaperText.row, strong = AtlasPaperText.rowStrong;
    final head = AtlasPaperText.smallStrong.copyWith(color: colors.muted);
    TableRow row(String a, String b, String c, {TextStyle? first, TextStyle? rest}) => TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
          children: [
            for (final (t, s) in [(a, first ?? strong), (b, rest ?? small), (c, rest ?? small)]) Padding(padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2), child: Text(t, style: s)),
          ],
        );
    return Table(columnWidths: const {0: FlexColumnWidth(5), 1: FlexColumnWidth(2), 2: FlexColumnWidth(5)}, children: [
      row(l10n.pdfWeaponName, l10n.pdfWeaponBonus, l10n.compWeaponDamage, first: head, rest: head),
      for (final w in data.weapons.take(maxPaperWeapons)) row(w.name, w.bonus, w.damage),
      for (var i = data.weapons.length; i < 4; i++) row(' ', '', ''),
    ]);
  }
}
