// SCHEDA — abilità e tiri salvezza (30/12/2026): nella linguetta Scheda solo quelle con competenza
// e "Tutte e tiri salvezza"; quel pulsante apre [AllChecks], le 18 abilità e i 6 tiri salvezza
// (disegno "scheda-abilita"). Ordine alfabetico nella lingua scelta. Calcoli: sheet_skills.dart.
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../domain/sheet/sheet_skills.dart';
import '../sheet_card.dart';
import '../sheet_why.dart';
import 'check_tile.dart';

/// Pulsante dei disegni: bordo del colore principale, testo in grassetto.
Widget sheetButton(BuildContext context, {required Key key, required String text, required VoidCallback onPressed, Widget? icon}) {
  final p = context.atlas;
  final style = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget),
    foregroundColor: p.textPrimary,
    // Pieno come le altre caselle: lo sfondo di classe non passa sotto.
    backgroundColor: p.surface,
    side: BorderSide(color: p.primary),
    padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.sm, vertical: AtlasSpacing.xs),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md)),
  );
  // Lo stile sta sul testo, non sul pulsante: così resta il carattere del tema.
  final label = Text(text, textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2));
  return icon == null
      ? OutlinedButton(key: key, style: style, onPressed: onPressed, child: label)
      : OutlinedButton.icon(key: key, style: style, onPressed: onPressed, icon: icon, label: label);
}

class ChecksSection {
  ChecksSection(this.context, this.why, this.checks) : _names = CreationNames.of(context, why.catalog);

  final BuildContext context;
  final SheetWhy why;
  final SheetSkills checks;
  final CreationNames _names;

  List<Widget> _skills({required bool all}) {
    final l = [for (final s in checks.skills) if (all || s.proficient) (_names.entry(s.of.code), s)]..sort((a, b) => a.$1.compareTo(b.$1));
    return [
      for (final (name, s) in l)
        CheckTile(
          key: Key('sheet-skill-${s.of.code}'),
          name: name,
          check: s,
          onTap: () => why.open('skill', name: name, value: s.bonus, note: why.note(context.l10n.sheetSkillNote, 'skill')),
        ),
    ];
  }

  List<Widget> _saves() => [
        for (final s in checks.saves)
          CheckTile(
            key: Key('sheet-save-${s.of.code}'),
            name: context.l10n.ruleAbilityName(s.of.code),
            check: s,
            onTap: () => why.open('save',
                name: context.l10n.sheetSaveName(context.l10n.ruleAbilityName(s.of.code)), value: s.bonus, note: why.note(context.l10n.sheetSaveNote, 'save')),
          ),
      ];

  /// Solo quelle con competenza, più il pulsante per vederle tutte.
  Widget proficient({required bool wide, required VoidCallback onAll}) {
    final l10n = context.l10n;
    final button = sheetButton(context, key: const Key('sheet-all-checks'), text: wide ? l10n.sheetAllChecksWide : l10n.sheetAllChecks, onPressed: onAll);
    final tiles = _skills(all: false);
    if (!wide) return checkGrid([...tiles, button]);
    return SheetCard(
      title: l10n.sheetSkills,
      icon: const AtlasIcon(AtlasIcons.setList),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final t in tiles) ...[t, const SizedBox(height: AtlasSpacing.sm)],
        button,
      ]),
    );
  }

  /// Le 18 abilità e i 6 tiri salvezza; sul computer in due riquadri affiancati.
  Widget all({required bool wide, required VoidCallback onBack}) {
    final l10n = context.l10n;
    final p = context.atlas;
    final back = Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(key: const Key('sheet-checks-back'), onPressed: onBack, icon: const Icon(Icons.arrow_back), label: Text(l10n.sheetChecksBack)),
    );
    final hint = Text(l10n.sheetChecksHint, style: AtlasText.subtitle.copyWith(color: p.textSecondary));
    Widget title(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.sm),
          child: Semantics(header: true, child: Text(text, style: AtlasText.optionTitle.copyWith(color: p.textPrimary))),
        );
    final skills = checkGrid(_skills(all: true)), saves = checkGrid(_saves());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      back,
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: SheetCard(title: l10n.sheetSkills, child: skills)),
          const SizedBox(width: AtlasSpacing.md),
          Expanded(flex: 2, child: SheetCard(title: l10n.sheetSaves, child: saves)),
        ])
      else ...[title(l10n.sheetSkills), skills, title(l10n.sheetSaves), saves],
      const SizedBox(height: AtlasSpacing.sm),
      hint,
    ]);
  }
}
