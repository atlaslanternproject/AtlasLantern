// SALI DI LIVELLO, passo 3 — le novità (disegno "livello-3", 30/12/2026): i privilegi nuovi con il
// loro testo, le scelte del livello (sottoclasse, talento, opzioni), gli incantesimi e "Vuoi
// cambiare qualcosa?". Le scelte vengono da domain/level_up/level_up_choices.dart e si fanno con
// gli stessi componenti della creazione.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_choice.dart';
import '../../../creation/presentation/creation_choice_section.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../domain/level_up/level_up_compare.dart';
import '../../domain/level_up/level_up_view.dart';
import '../sheet/features/sheet_feature_row.dart';
import '../sheet/sheet_card.dart';
import 'level_increase.dart';
import 'level_swaps.dart';
import 'level_titles.dart';

/// Le scelte di incantesimi della classe, ognuna nel suo riquadro.
const Set<String> _spellSlots = {'cantrips', 'book', 'bookExtra', 'prepared'};

class LevelNewsStep extends StatelessWidget {
  const LevelNewsStep({super.key, required this.view, required this.onChange});

  final LevelUpView view;
  final DraftChange onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final swapped = {for (final s in view.swaps) 'in.${s.slot}'};
    final features = [for (final f in newFeatures(view)) ?sheetFeatureRow(context, names, f.entryId, f.feature, showChoices: false)];
    final picks = [for (final c in view.choices) if (!_spellSlots.contains(c.id) && !swapped.contains(c.id)) c];
    final cards = [
      SheetCard(
        title: l10n.levelNewFeatures,
        child: features.isEmpty
            ? Text(l10n.levelNothingNew, style: AtlasText.body.copyWith(color: p.textSecondary))
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (i, w) in features.indexed) ...[if (i > 0) Divider(height: 1, color: p.border), w],
              ]),
      ),
      if (picks.isNotEmpty)
        SheetCard(
          title: l10n.levelChoices,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final c in picks)
              CreationChoiceFold(
                key: ValueKey('level-choice-${c.id}'),
                view: view,
                choice: c,
                onChange: onChange,
                title: levelChoiceTitle(l10n, names, view, c),
                // Un altro talento ha un altro modo di aumentare: si riparte.
                child: c.id == 'feat.abilities' ? LevelIncrease(key: ValueKey(view.draft.picks('feat').firstOrNull), view: view, choice: c, onChange: onChange) : null,
              ),
          ]),
        ),
      for (final c in view.choices) if (_spellSlots.contains(c.id)) _spells(context, names, c),
      if (view.swaps.isNotEmpty) LevelSwaps(view: view, onChange: onChange),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, w) in cards.indexed) ...[if (i > 0) const SizedBox(height: AtlasSpacing.sm2), w],
    ]);
  }

  Widget _spells(BuildContext context, CreationNames names, CreationChoice c) {
    final l10n = context.l10n;
    final spells = view.base.build.spells;
    final had = switch (c.id) { 'cantrips' => spells.cantrips.length, 'prepared' => spells.prepared.length, _ => spells.book.length };
    final title = switch (c.id) {
      'cantrips' => l10n.levelMoreCantrips(c.count),
      'prepared' => l10n.levelMoreSpells(c.count),
      'book' => l10n.levelMoreBook(c.count),
      _ => levelChoiceTitle(l10n, names, view, c),
    };
    return SheetCard(
      key: ValueKey('level-choice-${c.id}'),
      icon: const Icon(Icons.menu_book_outlined),
      title: title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(
          [
            if (c.id != 'bookExtra') l10n.levelSpellsFromTo(c.id, had, had + c.count),
            if (c.id != 'cantrips') l10n.levelSpellMax(highestSpellLevel(view.classData!, view.level)),
          ].join(' '),
          style: AtlasText.body.copyWith(color: context.atlas.textSecondary, height: 1.2),
        ),
        const SizedBox(height: AtlasSpacing.sm),
        CreationChoiceOptions(view: view, choice: c, onChange: onChange),
      ]),
    );
  }
}
