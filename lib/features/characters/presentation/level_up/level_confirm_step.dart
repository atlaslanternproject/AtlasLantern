// SALI DI LIVELLO, passo 4 — la conferma (disegno "livello-4", 30/12/2026): la tabella Cosa cambia /
// Prima / Dopo (domain/level_up/level_up_compare.dart) e le scelte fatte. Al posto di "Versioni
// precedenti" del disegno, che non esiste ancora, dice come si annulla davvero.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/tables/atlas_table.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../creation/presentation/creation_ability_card.dart' show signedNumber;
import '../../../creation/presentation/creation_names.dart';
import '../../domain/character.dart';
import '../../domain/level_up/level_up_compare.dart';
import '../../domain/level_up/level_up_view.dart';
import '../sheet/sheet_card.dart';
import 'level_swaps.dart';
import 'level_titles.dart';

String _cell(AppLocalizations l10n, String row, Object value) => switch (value) {
      final List<int> slots => switch ([for (final (i, n) in slots.indexed) if (n > 0) l10n.levelSlotsOf(n, i + 1)]) { [] => '0', final l => l.join(', ') },
      final int n when row == 'proficiency' || row == 'initiative' => signedNumber(n),
      _ => '$value',
    };

class LevelConfirmStep extends StatelessWidget {
  const LevelConfirmStep({super.key, required this.view, required this.before, required this.after});

  final LevelUpView view;
  final Character before;
  final Character after;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    String label(String row) => row.startsWith('AST') ? l10n.ruleAbilityName(row) : l10n.levelRow(row);
    final swapped = {for (final s in view.swaps) 'in.${s.slot}'};
    final chosen = [
      for (final c in view.choices)
        if (!swapped.contains(c.id) && view.draft.picks(c.id).isNotEmpty)
          (levelChoiceTitle(l10n, names, view, c), {for (final x in view.draft.picks(c.id)) names.option(c, x)}.join(', ')),
      for (final s in view.swaps)
        if ((view.left(s.slot).firstOrNull, view.draft.picks('in.${s.slot}').firstOrNull) case (final out?, final into?))
          (levelSwapTitle(l10n, names, view, s.slot), l10n.levelSwapDone(levelSwapName(names, s, out), levelSwapName(names, s, into))),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AtlasTable(
        key: const Key('level-table'),
        header: [l10n.levelTableWhat, l10n.levelTableBefore, l10n.levelTableAfter],
        rows: [
          for (final r in levelRows(before, after, view.catalog)) [label(r.row), _cell(l10n, r.row, r.before), _cell(l10n, r.row, r.after)],
        ],
      ),
      if (chosen.isNotEmpty) ...[
        const SizedBox(height: AtlasSpacing.sm2),
        SheetCard(
          title: l10n.levelYourChoices,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, (title, picks)) in chosen.indexed) ...[
              if (i > 0) const SizedBox(height: AtlasSpacing.sm),
              Text(title, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
              Text(picks, style: AtlasText.body.copyWith(color: p.textPrimary, height: 1.2)),
            ],
          ]),
        ),
      ],
      const SizedBox(height: AtlasSpacing.sm),
      Text(l10n.levelUndoHint, style: AtlasText.subtitle.copyWith(color: p.textSecondary)),
    ]);
  }
}
