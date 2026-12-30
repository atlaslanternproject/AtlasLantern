// Nome e apertura della pagina di "Continua da dove eri" (Q11-4, 09/12/2026).
// Dall'indirizzo salvato (last_page_provider.dart) al nome da mostrare: categorie del
// compendio, sottopagine delle impostazioni, voci della navigazione. Un indirizzo
// sconosciuto mostra solo il nome della sezione. Per aggiungere un nome: _settingsNames.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_routes.dart';
import '../../../app/main_shell.dart';
import '../../../compendium/domain/compendium_category.dart';
import '../../../l10n/app_localizations.dart';
import '../provider/last_page_provider.dart';

Map<String, String> _settingsNames(AppLocalizations l) => {
  AppRoutes.accountSettings: l.settingsAccount,
  AppRoutes.profileSettings: l.settingsProfile,
  AppRoutes.languageSettings: l.settingsLanguage,
  AppRoutes.appearanceSettings: l.settingsAppearance,
  AppRoutes.accessibilitySettings: l.settingsAccessibility,
  AppRoutes.gameplaySettings: l.settingsGameplay,
  AppRoutes.notificationSettings: l.settingsNotifications,
  AppRoutes.dataPrivacySettings: l.settingsDataPrivacy,
  AppRoutes.informationSettings: l.settingsInformation,
};

/// (titolo, sezione) della pagina [location].
(String, String) continueLabel(AppLocalizations l, String location) {
  if (location.startsWith(lastPageTab)) {
    final i = int.tryParse(location.substring(lastPageTab.length));
    return i == settingsNavIndex
        ? (l.navSettingsPage, l.navSettings)
        : (l.navCompendiumPage, l.navCompendium);
  }
  if (location.startsWith('${AppRoutes.compendium}/')) {
    final cat = CompendiumCategory.values
        .where((c) => location.endsWith('/${c.name}'))
        .firstOrNull;
    return (
      cat == null ? l.navCompendiumPage : l.compCategoryName(cat.name),
      l.navCompendium,
    );
  }
  // Ricerca ovunque (28/12/2026): si apre dalla Mappa.
  if (location == AppRoutes.search) return (l.searchTitle, l.navHome);
  return (_settingsNames(l)[location] ?? l.navSettings, l.navSettings);
}

/// Apre di nuovo la pagina [location].
void openContinue(BuildContext context, WidgetRef ref, String location) {
  if (location.startsWith(lastPageTab)) {
    final i = int.tryParse(location.substring(lastPageTab.length)) ?? 0;
    ref.read(navIndexProvider.notifier).select(i);
  } else {
    context.push(location);
  }
}
