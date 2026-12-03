// Parte bassa del riquadro di registrazione (register_card.dart): divisoria,
// "Accedi con Google", Discord (in arrivo) e "Hai già un account?".
// Prima di andare a Google salva "Rimani connesso" ([rememberMe]), come il login.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/storage/remember_me_storage.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/buttons/atlas_discord_button.dart';
import '../../../../core/widgets/buttons/atlas_google_button.dart';
import '../../../../core/widgets/common/atlas_divider.dart';
import '../../data/discord_oauth.dart';
import '../../data/discord_start.dart';

class RegisterSocialFooter extends StatelessWidget {
  const RegisterSocialFooter({super.key, required this.rememberMe});

  /// Scelta "Rimani connesso" del riquadro sopra.
  final bool rememberMe;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AtlasSpacing.lg),
        const AtlasDivider(),
        const SizedBox(height: AtlasSpacing.lg),
        AtlasGoogleButton(
          onPressed: () async {
            await RememberMeStorage.save(rememberMe);
            if (!context.mounted) return;
            context.go(AppRoutes.googleAuth);
          },
        ),
        const SizedBox(height: AtlasSpacing.sm2),
        // Senza onPressed mostra "Funzionalità in arrivo".
        AtlasDiscordButton(
          onPressed: discordAvailable
              ? () async {
                  await RememberMeStorage.save(rememberMe);
                  await startDiscord(DiscordMode.signin);
                }
              : null,
        ),
        const SizedBox(height: AtlasSpacing.md),
        TextButton(
          onPressed: () => context.go('/'),
          child: Text(context.l10n.authHaveAccount),
        ),
      ],
    );
  }
}
