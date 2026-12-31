// SCHEDA IN PDF — le sei caratteristiche con tiro salvezza e abilità sotto la loro caratteristica,
// come la scheda 2024 (regola 9 dei disegni). Usata dal foglio 1 (paper_main.dart).
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_paper_colors.dart';
import '../../../../../core/theme/atlas_paper_text.dart';
import '../../../../../rules/rules.dart';
import '../../../domain/sheet/sheet_skills.dart';
import 'paper_parts.dart';

class PaperAbility extends StatelessWidget {
  const PaperAbility({super.key, required this.colors, required this.ability, required this.score, required this.sheet, required this.skillName});

  final AtlasPaperColors colors;
  final Ast ability;
  final int score;
  final SheetSkills sheet;
  final String Function(Abl) skillName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final big = AtlasPaperText.modifier(context).copyWith(color: colors.ink);
    Widget row(SheetCheck<Object> c, String name, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.5),
          child: Row(children: [
            PaperDot(colors: colors, on: c.proficient, twice: c.expertise),
            SizedBox(width: 26, child: Text(signedPlus(c.bonus.value), textAlign: TextAlign.right, style: AtlasPaperText.rowStrong)),
            const SizedBox(width: 5),
            Expanded(child: Text(name, style: bold ? AtlasPaperText.rowStrong : AtlasPaperText.row)),
          ]),
        );
    return PaperBox(
      colors: colors,
      label: l10n.ruleAbilityName(ability.code),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: colors.accent, width: 2)),
            child: Text(signedPlus(abilityModifier(score)), style: big),
          ),
          const SizedBox(width: 10),
          Column(children: [
            Container(
              width: 40,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(border: Border.all(color: colors.main, width: 1.2), borderRadius: BorderRadius.circular(7)),
              child: Text('$score', style: AtlasPaperText.field),
            ),
            Text(l10n.pdfScore, style: AtlasPaperText.tiny.copyWith(color: colors.muted)),
          ]),
        ]),
        const SizedBox(height: 4),
        row(sheet.saves.firstWhere((s) => s.of == ability), l10n.pdfSave, bold: true),
        Divider(height: 4, thickness: 1.2, color: colors.main),
        for (final s in sheet.skills)
          if (s.of.ast == ability) row(s, skillName(s.of)),
      ]),
    );
  }
}
