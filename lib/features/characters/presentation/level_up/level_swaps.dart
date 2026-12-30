// SALI DI LIVELLO — "Vuoi cambiare qualcosa?" (disegno "livello-3", 30/12/2026): una riga chiusa per
// ogni cosa che la classe permette di sostituire salendo di livello (dati delle classi). Aperta: che
// cosa si lascia, poi che cosa si prende. È facoltativo: togliendo la prima scelta torna tutto come
// prima. Sostituibili: levelSwaps in domain/level_up/level_up_slots.dart.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/cards/atlas_fold_row.dart';
import '../../../creation/presentation/creation_choice_section.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../../creation/presentation/creation_widgets.dart';
import '../../domain/level_up/level_up_slots.dart';
import '../../domain/level_up/level_up_view.dart';
import '../sheet/features/sheet_feature_row.dart';
import '../sheet/sheet_card.dart';
import 'level_titles.dart';

/// Nome di un codice di una sostituzione: opzione di classe o voce della Biblioteca.
String levelSwapName(CreationNames names, LevelSwap s, String code) =>
    s.choice?.options.where((o) => o.code == code).map((o) => localName(o.name, names.lang)).firstOrNull ?? names.entry(code);

class LevelSwaps extends StatelessWidget {
  const LevelSwaps({super.key, required this.view, required this.onChange});

  final LevelUpView view;
  final DraftChange onChange;

  @override
  Widget build(BuildContext context) => SheetCard(
        title: context.l10n.levelSwapTitle,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, s) in view.swaps.indexed) ...[if (i > 0) Divider(height: 1, color: context.atlas.border), _row(context, s)],
        ]),
      );

  Widget _row(BuildContext context, LevelSwap s) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final out = view.left(s.slot).firstOrNull;
    final into = view.choice(inSlot(s.slot));
    final now = into == null ? null : view.draft.picks(into.id).firstOrNull;
    final title = AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold);
    String name(String code) => levelSwapName(names, s, code);
    return AtlasFoldRow(
      key: Key('level-swap-${s.slot}'),
      flat: true,
      leading: Icon(Icons.sync, color: p.primary),
      title: levelSwapTitle(l10n, names, view, s.slot),
      preview: out == null ? l10n.levelOptional : (now == null ? l10n.levelSwapHalf(name(out)) : l10n.levelSwapDone(name(out), name(now))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l10n.levelSwapOut, style: title),
        const SizedBox(height: AtlasSpacing.sm),
        CreationChips(
          keyPrefix: 'level-out-${s.slot}',
          options: [for (final code in s.owned.toSet()) CreationOption(code, name(code))],
          selected: [?out],
          onChanged: (l) => onChange((d) => d.withPicks(outSlot(s.slot), l)),
        ),
        if (into != null) ...[
          const SizedBox(height: AtlasSpacing.md),
          Text(l10n.levelSwapIn, style: title),
          const SizedBox(height: AtlasSpacing.sm),
          CreationChoiceOptions(view: view, choice: into, onChange: onChange),
        ],
      ]),
    );
  }
}
