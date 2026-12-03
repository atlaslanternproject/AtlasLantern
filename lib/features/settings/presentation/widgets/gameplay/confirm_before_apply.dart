// "Chiedi conferma prima di applicare danni o effetti suggeriti" (Gameplay,
// 03/12/2026). UNICO punto: ogni funzione che applica un danno o un effetto
// proposto dall'app (quando arriveranno: personaggi, combattimento) chiama
// confirmBeforeApply prima di cambiare i dati. L'app propone, il giocatore o il
// DM decide (regola di CLAUDE.md).
// Restituisce true se si può applicare (conferma data o richiesta spenta).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../provider/gameplay_provider.dart';

Future<bool> confirmBeforeApply(
  BuildContext context,
  WidgetRef ref, {
  required String description, // es. "8 danni da fuoco a Thorin"
}) async {
  if (!ref.read(gameplayProvider).confirmApply) return true;
  // Domanda di conferma comune (atlas_popup.dart).
  return showAtlasConfirm(
    context,
    icon: Icons.help_outline,
    title: context.l10n.applyConfirmTitle,
    message: description,
    confirmText: context.l10n.applyConfirmButton,
  );
}
