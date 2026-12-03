// Pagina principale delle impostazioni (come AmaterasuTrip, decisione del 01/12/2026):
// menu di card che aprono le sottopagine, stessa distanza tra le card, logout in fondo.
// Notifiche: voce "in arrivo" (arriverà con le campagne), nessuna sottopagina.
// Per aggiungere una voce: nuova card qui + rotta in app_routes.dart e router.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';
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
        iconAsset: AtlasIcons.setAccount,
        title: l10n.settingsAccount,
        subtitle: l10n.settingsAccountSubtitle,
        onTap: () => open(AppRoutes.accountSettings),
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setProfile,
        title: l10n.settingsProfile,
        subtitle: l10n.settingsProfileSubtitle,
        onTap: () => open(AppRoutes.profileSettings),
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setLanguage,
        title: l10n.settingsLanguage,
        subtitle: l10n.settingsLanguageSubtitle,
        onTap: () => open(AppRoutes.languageSettings),
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setAppearance,
        title: l10n.settingsAppearance,
        subtitle: l10n.settingsAppearanceSubtitle,
        onTap: () => open(AppRoutes.appearanceSettings),
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setGameplay,
        title: l10n.settingsGameplay,
        subtitle: l10n.settingsGameplaySubtitle,
        onTap: () => open(AppRoutes.gameplaySettings),
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setNotifications,
        title: l10n.settingsNotifications,
        subtitle: l10n.settingsNotificationsSubtitle,
        comingSoon: true,
        comingSoonMessage: l10n.settingsNotificationsComingSoon,
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setPrivacy,
        title: l10n.settingsDataPrivacy,
        subtitle: l10n.settingsDataPrivacySubtitle,
        onTap: () => open(AppRoutes.dataPrivacySettings),
      ),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setInformation,
        title: l10n.settingsInformation,
        subtitle: l10n.settingsInformationSubtitle,
        onTap: () => open(AppRoutes.informationSettings),
      ),
    ];

    // Titolo fisso in alto (stesso componente delle sottopagine, senza freccia).
    return AtlasFixedHeaderPage(
      title: l10n.settingsTitle,
      // Margini, larghezza massima e distanza tra le card: AtlasPageList.
      body: AtlasPageList(footer: const [LogoutButton()], children: cards),
    );
  }
}
