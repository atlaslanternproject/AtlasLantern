// Pagina principale delle impostazioni (come AmaterasuTrip, ordine del 03/12/2026):
// Account, Profilo, Lingua, Aspetto, Accessibilità, Gameplay, Notifiche,
// Dati e privacy, Permessi, Informazioni; in fondo "Ripristina impostazioni
// predefinite" ed Esci (rosso, con conferma).
// In alto il campo di ricerca FISSO: con del testo l'elenco mostra le voci trovate
// (settings_search.dart). Notifiche: "in arrivo" fino al suo sotto-passo.
// Per aggiungere una voce: nuova card qui + rotta in app_routes.dart e settings_routes.dart
// + riga in settings_search.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/layout/atlas_fixed_header_page.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/layout/atlas_page_list.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/settings_provider.dart';
import '../widgets/account/logout_button.dart';
import '../widgets/reset_settings_button.dart';
import '../widgets/settings_search_field.dart';
import '../widgets/settings_search_results.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // Carica le scelte salvate (modalità dei dadi) quando si aprono le impostazioni.
    ref.watch(settingsLoaderProvider);
    final l10n = context.l10n;
    void open(String route) => context.push(route);
    AtlasSettingsCard card(String? asset, String title, String subtitle, String route,
            {IconData? icon}) =>
        AtlasSettingsCard(
          iconAsset: asset,
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: () => open(route),
        );

    final cards = [
      card(AtlasIcons.setAccount, l10n.settingsAccount, l10n.settingsAccountSubtitle,
          AppRoutes.accountSettings),
      card(AtlasIcons.setProfile, l10n.settingsProfile, l10n.settingsProfileSubtitle,
          AppRoutes.profileSettings),
      card(AtlasIcons.setLanguage, l10n.settingsLanguage, l10n.settingsLanguageSubtitle,
          AppRoutes.languageSettings),
      card(AtlasIcons.setAppearance, l10n.settingsAppearance,
          l10n.settingsAppearanceSubtitle, AppRoutes.appearanceSettings),
      // Icona del proprietario per Accessibilità: DA RICEVERE (per ora quella di Flutter).
      card(null, l10n.settingsAccessibility, l10n.settingsAccessibilitySubtitle,
          AppRoutes.accessibilitySettings,
          icon: Icons.accessibility_new),
      card(AtlasIcons.setGameplay, l10n.settingsGameplay, l10n.settingsGameplaySubtitle,
          AppRoutes.gameplaySettings),
      AtlasSettingsCard(
        iconAsset: AtlasIcons.setNotifications,
        title: l10n.settingsNotifications,
        subtitle: l10n.settingsNotificationsSubtitle,
        comingSoon: true,
        comingSoonMessage: l10n.settingsNotificationsComingSoon,
      ),
      card(AtlasIcons.setPrivacy, l10n.settingsDataPrivacy,
          l10n.settingsDataPrivacySubtitle, AppRoutes.dataPrivacySettings),
      card(AtlasIcons.setPermissions, l10n.dataPermissions, l10n.dataPermissionsSubtitle,
          AppRoutes.permissionsSettings),
      card(AtlasIcons.setInformation, l10n.settingsInformation,
          l10n.settingsInformationSubtitle, AppRoutes.informationSettings),
    ];

    // Titolo fisso in alto (stesso componente delle sottopagine, senza freccia),
    // sotto il campo di ricerca fisso; scorre solo l'elenco.
    return AtlasFixedHeaderPage(
      title: l10n.settingsTitle,
      body: Column(
        children: [
          SettingsSearchField(onChanged: (q) => setState(() => _query = q)),
          const SizedBox(height: AtlasSpacing.sm),
          Expanded(
            child: _query.trim().isEmpty
                // Margini, larghezza massima e distanza tra le card: AtlasPageList.
                ? AtlasPageList(
                    footer: const [ResetSettingsButton(), LogoutButton()],
                    children: cards,
                  )
                : SettingsSearchResults(query: _query),
          ),
        ],
      ),
    );
  }
}
