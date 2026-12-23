// PERSONAGGI — "Elimina" un personaggio (F5.3, 22/12/2026): conferma nel pop-up comune
// con Lucien serio (come ogni cancellazione) e pulsante rosso; poi elimina da tutti i
// dispositivi (anche senza rete: parte appena torna). true = eliminato.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../domain/character.dart';
import '../providers/character_actions.dart';

Future<bool> confirmDeleteCharacter(BuildContext context, WidgetRef ref, Character c) async {
  final l10n = context.l10n;
  final ok = await showAtlasConfirm(
    context,
    title: l10n.characterDeleteTitle(c.base.name),
    message: l10n.characterDeleteBody,
    confirmText: l10n.characterDelete,
    destructive: true,
  );
  if (ok) ref.read(characterActionsProvider).delete(c.id);
  return ok;
}
