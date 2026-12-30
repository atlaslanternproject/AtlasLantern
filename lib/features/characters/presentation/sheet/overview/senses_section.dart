// SCHEDA — sensi, lingue e resistenze (disegno "scheda", 30/12/2026): sul telefono una riga chiusa
// con l'anteprima, sul computer due riquadri. Qui sta anche la taglia, con il suo "?" del glossario
// (29/12/2026). Calcoli: sheet_skills.dart.
import 'package:flutter/material.dart';
import '../../../../../compendium/domain/glossary.dart';
import '../../../../../compendium/presentation/glossary/glossary_help.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../../rules/rules.dart';
import '../../../../creation/presentation/creation_names.dart';
import '../../../domain/character.dart';
import '../../../domain/sheet/sheet_skills.dart';
import '../../character_labels.dart';
import '../sheet_card.dart';
import '../sheet_why.dart';

class SensesSection extends StatelessWidget {
  const SensesSection({super.key, required this.character, required this.why, required this.passive, required this.feet, required this.wide});

  final Character character;
  final SheetWhy why;
  final Explained<int> passive;
  final String Function(int feet) feet;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, why.catalog);
    final s = sheetSenses(character.base, why.catalog);
    final ranges = [
      for (final (id, v) in [('darkvision', s.darkvision), ('tremorsense', s.tremorsense), ('truesight', s.truesight)])
        if (v != null) (id, feet(v)),
    ];
    final style = AtlasText.body.copyWith(color: p.textPrimary, height: 1.2);
    Widget line(Widget icon, String text, {String? value, Widget? end, Key? key, VoidCallback? onTap}) => InkWell(
          key: key,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
            child: Row(children: [
              IconTheme(data: IconThemeData(color: p.primary, size: 22), child: icon),
              const SizedBox(width: AtlasSpacing.sm2),
              Expanded(child: Text(text, style: style)),
              if (value != null) Text(value, style: style.copyWith(fontWeight: FontWeight.bold)),
              ?end,
            ]),
          ),
        );
    final senses = [
      line(const Icon(Icons.visibility_outlined), l10n.sheetPassivePerception,
          value: '${passive.value}',
          key: const Key('sheet-passive'),
          onTap: () => why.open('passive', name: l10n.sheetPassivePerception, value: passive, note: why.note(l10n.sheetPassiveNote, 'skill'), plainFirst: true)),
      for (final (id, v) in ranges) line(const Icon(Icons.bedtime_outlined), l10n.sheetSense(id), value: v, key: Key('sheet-sense-$id')),
    ];
    final others = [
      line(const AtlasIcon(AtlasIcons.setLanguage), s.languages.isEmpty ? l10n.sheetNoLanguages : s.languages.map(names.entry).join(', '), key: const Key('sheet-languages')),
      if (s.resistances.isNotEmpty)
        line(const Icon(Icons.shield_outlined), l10n.sheetResistances(s.resistances.map((d) => names.entry(d.code)).join(', ')), key: const Key('sheet-resistances')),
      line(const Icon(Icons.height), l10n.characterSizeLine(sizeLabel(l10n, character.base.size)), end: const GlossaryHelpButton(termId: GlossaryTerm.size)),
    ];
    if (wide) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetCard(title: l10n.sheetSenses, icon: const Icon(Icons.visibility_outlined), child: Column(children: senses)),
        const SizedBox(height: AtlasSpacing.md),
        SheetCard(title: l10n.sheetLanguagesResistances, icon: const AtlasIcon(AtlasIcons.navCompendium), child: Column(children: others)),
      ]);
    }
    return AtlasFoldRow(
      key: const Key('sheet-senses'),
      leading: Icon(Icons.visibility_outlined, color: p.primary),
      title: l10n.sheetSensesFold,
      preview: ['${l10n.sheetPassivePerception} ${passive.value}', for (final (id, v) in ranges) '${l10n.sheetSense(id)} $v'].join(', '),
      child: Column(children: [...senses, ...others]),
    );
  }
}
