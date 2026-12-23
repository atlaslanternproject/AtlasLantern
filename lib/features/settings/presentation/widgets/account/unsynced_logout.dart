// USCITA CON MODIFICHE NON ANCORA ONLINE (F5.2, 22/12/2026, richiesta del proprietario).
// Dopo la conferma di "Esci", se ci sono modifiche che il server non ha ancora ricevuto
// (o che ha rifiutato) compare un avviso nel pop-up comune con tre scelte:
// - "Riconnettiti e riprova": controlla di nuovo (se nel frattempo sono arrivate, esce);
// - "Esci comunque": esce e le modifiche si perdono (l'utente è stato avvisato);
// - "Resta" (o un tocco fuori): non esce. Nessuna modifica si cancella in silenzio.
// Usato da logout_button.dart e sign_out_all_card.dart.
import 'package:flutter/material.dart';

import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../auth/providers/auth_controller.dart';

enum _Choice { retry, exit }

/// true se si può uscire (nessuna modifica in sospeso, o "Esci comunque").
Future<bool> confirmUnsyncedLogout(BuildContext context, AuthController controller) async {
  while (await controller.hasUnsyncedChanges()) {
    if (!context.mounted) return false;
    final l10n = context.l10n;
    final choice = await showAtlasPopup<_Choice>(
      context,
      (popupContext) => AtlasPopup(
        iconAsset: AtlasIcons.setLogout,
        title: l10n.logoutUnsyncedTitle,
        message: l10n.logoutUnsyncedBody,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(popupContext),
            child: Text(l10n.logoutStay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(popupContext, _Choice.retry),
            child: Text(l10n.logoutUnsyncedRetry),
          ),
          AtlasPopupButton(
            text: l10n.logoutUnsyncedExit,
            destructive: true,
            onPressed: () => Navigator.pop(popupContext, _Choice.exit),
          ),
        ],
      ),
    );
    if (choice == _Choice.exit) return true;
    if (choice != _Choice.retry) return false; // "Resta" o tocco fuori
  }
  return true;
}
