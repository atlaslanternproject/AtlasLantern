// OSPITE — pop-up "Serve l'accesso" (22/12/2026): compare quando un ospite tocca qualcosa
// che si salva (preferiti, "Aggiungi all'inventario"…). Spiega perché e porta a Entra o
// Registrati; "Non ora" lo chiude e si resta nella Biblioteca. Stesso pop-up dell'app
// (AtlasPopup), niente barre dal basso. Testi: signInNeeded* nei file di traduzione.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';

/// Mostra l'invito; [reason] = cosa voleva fare (es. "salvare i preferiti").
Future<void> showSignInPrompt(BuildContext context, String reason) async {
  final router = GoRouter.of(context);
  final route = await showAtlasPopup<String>(
    context,
    (popupContext) => AtlasPopup(
      iconAsset: AtlasIcons.setSignIn,
      title: popupContext.l10n.signInNeededTitle,
      message: popupContext.l10n.signInNeededBody(reason),
      actions: [
        TextButton(
          key: const Key('sign-in-later'),
          onPressed: () => Navigator.pop(popupContext),
          child: Text(popupContext.l10n.signInNeededLater),
        ),
        TextButton(
          key: const Key('sign-in-register'),
          onPressed: () => Navigator.pop(popupContext, AppRoutes.register),
          child: Text(popupContext.l10n.guestRegister),
        ),
        AtlasPopupButton(
          key: const Key('sign-in-login'),
          text: popupContext.l10n.guestSignIn,
          onPressed: () => Navigator.pop(popupContext, AppRoutes.login),
        ),
      ],
    ),
  );
  if (route != null) router.go(route);
}
