// Cornice delle pagine per gli OSPITI (Biblioteca per gli ospiti, 22/12/2026): al posto
// della navigazione (personaggi, dadi e impostazioni chiedono l'accesso) una barra in basso
// con la fonte ("Contenuti SRD 5.2.1, CC-BY-4.0") e i pulsanti Entra e Registrati.
// La usa main_shell.dart quando isGuestProvider è true. Colori dal tema, aree da 48 px.
// Telefono stretto o testo grande (AtlasLayout.isCramped): solo "Entra o registrati", che
// apre il pop-up con le due scelte (sign_in_prompt.dart): la barra non copre la pagina.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/l10n/l10n_extension.dart';
import '../core/theme/atlas_layout.dart';
import '../core/theme/atlas_palette.dart';
import '../core/theme/atlas_spacing.dart';
import '../core/theme/atlas_typography.dart';
import '../features/auth/presentation/widgets/sign_in_prompt.dart';
import 'app_routes.dart';

class GuestShell extends StatelessWidget {
  const GuestShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(body: child, bottomNavigationBar: const GuestBar());
}

class GuestBar extends StatelessWidget {
  const GuestBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    const tall = Size(AtlasLayout.minTouchTarget, AtlasLayout.minTouchTarget);
    final cramped = AtlasLayout.isCramped(MediaQuery.sizeOf(context).width, MediaQuery.textScalerOf(context).scale(1));
    final primary = FilledButton.styleFrom(minimumSize: tall, backgroundColor: p.primary, foregroundColor: p.onPrimary);
    return Material(
      key: const Key('guest-bar'),
      color: p.raisedSurface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtlasSpacing.md, vertical: AtlasSpacing.sm),
            child: cramped
                ? FilledButton(
                    key: const Key('guest-join'),
                    style: primary,
                    onPressed: () => showSignInPrompt(context, l10n.signInReasonGuest),
                    child: Text(l10n.guestJoin, textAlign: TextAlign.center),
                  )
                : Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AtlasSpacing.sm,
                    runSpacing: AtlasSpacing.xs,
                    children: [
                      Text(
                        l10n.guestBarBody,
                        textAlign: TextAlign.center,
                        style: AtlasText.subtitle.copyWith(color: p.textSecondary),
                      ),
                      OutlinedButton(
                        key: const Key('guest-register'),
                        style: OutlinedButton.styleFrom(minimumSize: tall, foregroundColor: p.textPrimary),
                        onPressed: () => context.go(AppRoutes.register),
                        child: Text(l10n.guestRegister),
                      ),
                      FilledButton(
                        key: const Key('guest-sign-in'),
                        style: primary,
                        onPressed: () => context.go(AppRoutes.login),
                        child: Text(l10n.guestSignIn),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
