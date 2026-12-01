// Pagina principale delle impostazioni (come AmaterasuTrip, decisione del 01/12/2026):
// menu di card che aprono le sottopagine, stessa distanza tra le card, logout in fondo.
// Notifiche: voce "in arrivo" (arriverà con le campagne), nessuna sottopagina.
// Per aggiungere una voce: nuova card qui + rotta in app_routes.dart e router.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/settings_provider.dart';
import '../widgets/account/logout_button.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Carica le scelte salvate (modalità dei dadi) quando si aprono le impostazioni.
    ref.watch(settingsLoaderProvider);
    final l10n = context.l10n;
    void open(String route) => context.push(route);

    final cards = [
      AtlasSettingsCard(
        icon: Icons.lock_outline,
        title: l10n.settingsAccount,
        subtitle: l10n.settingsAccountSubtitle,
        onTap: () => open(AppRoutes.accountSettings),
      ),
      AtlasSettingsCard(
        icon: Icons.person_outline,
        title: l10n.settingsProfile,
        subtitle: l10n.settingsProfileSubtitle,
        onTap: () => open(AppRoutes.profileSettings),
      ),
      AtlasSettingsCard(
        icon: Icons.language,
        title: l10n.settingsLanguage,
        subtitle: l10n.settingsLanguageSubtitle,
        onTap: () => open(AppRoutes.languageSettings),
      ),
      AtlasSettingsCard(
        icon: Icons.palette_outlined,
        title: l10n.settingsAppearance,
        subtitle: l10n.settingsAppearanceSubtitle,
        onTap: () => open(AppRoutes.appearanceSettings),
      ),
      AtlasSettingsCard(
        icon: Icons.casino_outlined,
        title: l10n.settingsGameplay,
        subtitle: l10n.settingsGameplaySubtitle,
        onTap: () => open(AppRoutes.gameplaySettings),
      ),
      AtlasSettingsCard(
        icon: Icons.notifications_none_outlined,
        title: l10n.settingsNotifications,
        subtitle: l10n.settingsNotificationsSubtitle,
        comingSoon: true,
        comingSoonMessage: l10n.settingsNotificationsComingSoon,
      ),
      AtlasSettingsCard(
        icon: Icons.shield_outlined,
        title: l10n.settingsDataPrivacy,
        subtitle: l10n.settingsDataPrivacySubtitle,
        onTap: () => open(AppRoutes.dataPrivacySettings),
      ),
      AtlasSettingsCard(
        icon: Icons.info_outline,
        title: l10n.settingsInformation,
        subtitle: l10n.settingsInformationSubtitle,
        onTap: () => open(AppRoutes.informationSettings),
      ),
    ];

    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            children: [
              Text(
                l10n.settingsTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: context.atlas.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AtlasSpacing.lg),
              for (final card in cards) ...[
                card,
                const SizedBox(height: AtlasSpacing.sm),
              ],
              const SizedBox(height: AtlasSpacing.md),
              const LogoutButton(),
            ],
          ),
        ),
      ),
    );
  }
}
