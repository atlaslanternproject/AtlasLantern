// Pagina di accesso: immagine d'ingresso + riquadro di accesso (LoginCard),
// con la base comune delle pagine d'ingresso (atlas_entry_page.dart).
// Sotto (22/12/2026): "Sfoglia la Biblioteca senza accesso" (Biblioteca per gli ospiti,
// in sola lettura: access_rules.dart, isGuestRoute).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/layout/atlas_entry_page.dart';
import '../../../../core/widgets/layout/atlas_hero.dart';
import '../widgets/login_card.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AtlasEntryPage(
      heroAsset: AtlasHero.login,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LoginCard(),
          const SizedBox(height: AtlasSpacing.sm),
          TextButton.icon(
            key: const Key('guest-browse-library'),
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget)),
            onPressed: () => context.go(AppRoutes.compendium),
            icon: const AtlasIcon(AtlasIcons.navCompendium),
            label: Text(context.l10n.guestBrowseLibrary, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
