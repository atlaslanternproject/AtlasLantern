// SCHEDA, STATO DI GIOCO — segnare qualcosa (31/12/2026): si parte sempre dal personaggio com'è ADESSO
// nell'elenco (non da quello della schermata, che può essere vecchio di un tocco) e si ricorda
// l'azione per "Annulla" (PlayUndoRow, sotto la testata).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../domain/character.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../providers/character_actions.dart';
import '../../../providers/character_providers.dart';
import '../../../providers/game_state_provider.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_edit.dart';

/// Il personaggio com'è ora; null = eliminato altrove o si può solo guardare.
Character? currentCharacter(WidgetRef ref, String id) {
  final listing = ref.read(characterListProvider).value;
  return listing == null || !listing.canEdit(id) ? null : listing.byId(id);
}

/// Applica [change] e lo salva; [label] = come si chiama in "Annulla". null = niente da fare.
Character? playChange(WidgetRef ref, String id, String label, Character Function(Character c, SheetState view) change) {
  final before = currentCharacter(ref, id);
  if (before == null) return null;
  final after = applyCharacterChange(ref, before, (c) => change(c, sheetState(c, ref.read(sheetCatalogProvider))));
  if (after == null || identical(after, before)) return null;
  ref.read(lastPlayProvider.notifier).put((label: label, before: before, after: after));
  return after;
}

/// "Annulla: 12 danni". Compare dopo un'azione e sparisce quando si annulla.
class PlayUndoRow extends ConsumerWidget {
  const PlayUndoRow({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastPlayProvider);
    if (last == null || last.after.id != characterId || !ref.watch(gameStateProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const Key('play-undo'),
        style: TextButton.styleFrom(minimumSize: const Size(0, AtlasLayout.minTouchTarget)),
        icon: const Icon(Icons.undo),
        label: Text(l10n.playUndo(last.label)),
        onPressed: () {
          final complete = ref.read(characterActionsProvider).undo(last.before, last.after);
          ref.read(lastPlayProvider.notifier).put(null);
          if (!complete) showAtlasMessage(context, l10n.characterUndoPartial);
        },
      ),
    );
  }
}
