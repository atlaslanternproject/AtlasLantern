// SALI DI LIVELLO — "Annulla l'ultima salita" dentro ingranaggio > Modifica (31/12/2026, richiesta di
// Yato): conferma con la tabella Adesso / Dopo e l'elenco di ciò che esce e che torna. Si può solo
// sul dispositivo dove si è saliti (level_up_undo.dart): altrimenti, dal 2º livello, una riga lo dice.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../creation/presentation/creation_names.dart';
import '../../data/last_level_store.dart';
import '../../domain/character.dart';
import '../../domain/level_up/level_up_compare.dart';
import '../../domain/level_up/level_up_undo.dart';
import '../../providers/character_providers.dart';
import '../../providers/sheet_providers.dart';
import '../sheet/sheet_edit.dart';
import 'level_table.dart';

class LevelUndoSection extends ConsumerWidget {
  const LevelUndoSection({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = ref.watch(characterListProvider).value?.byId(characterId);
    if (c == null || c.base.build.level < 2) return const SizedBox.shrink();
    final after = withoutLastLevel(c, ref.watch(lastLevelsProvider)[c.id]);
    return Padding(
      padding: const EdgeInsets.only(top: AtlasSpacing.md),
      child: after == null
          ? Text(l10n.levelUndoNotHere, key: const Key('level-undo-not-here'), style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary))
          : OutlinedButton.icon(
              key: const Key('level-undo-last'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
              icon: const Icon(Icons.undo),
              label: Text(l10n.levelUndoLast, textAlign: TextAlign.center),
              onPressed: () => _ask(context, ref, c, after),
            ),
    );
  }

  Future<void> _ask(BuildContext context, WidgetRef ref, Character now, Character after) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final ok = await showAtlasPopup<bool>(context, (_) => _UndoPopup(now: now, after: after));
    if (ok != true || !context.mounted) return;
    if (applyCharacterChange(ref, now, (_) => after) == null) return;
    ref.read(lastLevelsProvider.notifier).put(now.id, null).ignore();
    navigator.pop(); // chiude Modifica: i suoi dati erano del livello di prima
    final root = navigator.context;
    if (root.mounted) await showAtlasMessage(root, l10n.levelUndone);
  }
}

class _UndoPopup extends ConsumerWidget {
  const _UndoPopup({required this.now, required this.after});

  final Character now;
  final Character after;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(sheetCatalogProvider);
    final names = CreationNames.of(context, catalog);
    Set<String> picks(Character c) {
      final b = c.base.build;
      return {for (final k in b.classes) ?k.subclass, for (final f in b.feats) f.id, ...b.spells.cantrips, ...b.spells.prepared, ...b.spells.book};
    }

    final a = picks(now), b = picks(after);
    final style = AtlasText.body.copyWith(color: context.atlas.textPrimary, height: 1.2);
    return AtlasPopup(
      icon: Icons.undo,
      title: l10n.levelUndoLast,
      message: l10n.levelUndoAsk(now.base.name, after.base.build.level),
      content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: AtlasSpacing.md),
        if (ref.watch(sheetReadyProvider)) LevelTable(rows: levelRows(now, after, catalog), before: l10n.levelTableNow),
        for (final (key, text, ids) in [('out', l10n.levelUndoOut, a.difference(b)), ('back', l10n.levelUndoBack, b.difference(a))])
          if (ids.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: AtlasSpacing.sm), child: Text('$text ${ids.map(names.entry).join(', ')}', key: Key('level-undo-$key'), style: style)),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.levelUndoKeeps, style: AtlasText.subtitle.copyWith(color: context.atlas.textSecondary)),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.levelUndoStay(now.base.build.level))),
        AtlasPopupButton(key: const Key('level-undo-confirm'), text: l10n.levelUndo, onPressed: () => Navigator.pop(context, true)),
      ],
    );
  }
}
