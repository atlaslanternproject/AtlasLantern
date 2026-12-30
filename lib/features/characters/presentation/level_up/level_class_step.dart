// SALI DI LIVELLO, passo 1 — la classe (disegno "livello-1", 30/12/2026): il livello nuovo e, in una
// riga, che cosa porta. "Una classe nuova" del disegno arriverà con la multiclasse: finché non c'è,
// non si mostra. Lo stesso per l'avviso del DM (campagne).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../compendium/presentation/entry_icon.dart';
import '../../../creation/domain/creation_draft.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../../creation/presentation/creation_theme.dart';
import '../../domain/level_up/level_up_compare.dart';
import '../../domain/level_up/level_up_view.dart';
import '../sheet/features/sheet_feature_row.dart';

class LevelClassStep extends StatelessWidget {
  const LevelClassStep({super.key, required this.view});

  final LevelUpView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final names = CreationNames.of(context, view.catalog);
    final cls = view.cls!;
    final plain = LevelUpView(const CreationDraft(), view.catalog, view.base, index: view.index);
    int count(String id) => plain.choice(id)?.count ?? 0;
    final gains = [
      l10n.levelMoreHp,
      if (plain.choice('subclass') != null) l10n.levelSubclass,
      for (final f in newFeatures(plain)) localName(f.feature.feature.name, names.lang),
      if (count('cantrips') case final n when n > 0) l10n.levelMoreCantrips(n),
      if (count('book') + count('bookExtra') case final n when n > 0) l10n.levelMoreBook(n),
      if (count('prepared') case final n when n > 0) l10n.levelMoreSpells(n),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.levelWhichClass, style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
      const SizedBox(height: AtlasSpacing.sm),
      MergeSemantics(
        child: CreationCard(
          key: const Key('level-class'),
          child: Row(children: [
            EntryIcon(entry: cls, size: 48),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.creationClassLevel(cls.displayName(names.lang), view.level),
                    style: AtlasText.cardTitle.copyWith(color: p.textPrimary).withTitleFont(context)),
                Text(gains.toSet().join(', '), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
              ]),
            ),
          ]),
        ),
      ),
    ]);
  }
}
