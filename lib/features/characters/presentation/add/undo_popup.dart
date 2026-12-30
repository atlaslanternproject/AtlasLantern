// PERSONAGGI — "Fatto" con "Annulla" (31/12/2026), per le aggiunte e le rimozioni dalla scheda.
// L'annullamento tocca solo ciò che l'azione ha cambiato (character_undo.dart).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../domain/character.dart';
import '../../providers/character_actions.dart';

Future<void> showDoneWithUndo(BuildContext context, CharacterActions actions, {required String message, required Character before, required Character after}) async {
  final l10n = context.l10n;
  final undo = await showAtlasPopup<bool>(
    context,
    (popup) => AtlasPopup(
      icon: Icons.check_circle_outline,
      message: message,
      actions: [
        TextButton(key: const Key('done-undo'), onPressed: () => Navigator.pop(popup, true), child: Text(l10n.itemUndo)),
        AtlasPopupButton(key: const Key('done-ok'), text: l10n.commonUnderstood, onPressed: () => Navigator.pop(popup, false)),
      ],
    ),
  );
  if (undo != true) return;
  final complete = actions.undo(before, after);
  if (context.mounted) await showAtlasMessage(context, complete ? l10n.itemUndone : l10n.characterUndoPartial);
}
