// Ricerca nelle impostazioni (campo fisso in alto, decisione del 03/12/2026).
// [settingsSearchIndex] elenca le pagine e le voci principali con la pagina in cui
// si trovano; [searchSettings] filtra senza badare a maiuscole e accenti.
// Per far trovare una voce nuova: aggiungerla qui sotto (stessa rotta della pagina).
import 'package:flutter/widgets.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/l10n/l10n_extension.dart';

class SettingsSearchEntry {
  const SettingsSearchEntry(this.title, this.page, this.route);

  /// Nome della voce (es. "Tema").
  final String title;

  /// Pagina in cui si trova (es. "Aspetto"); uguale a [title] per le pagine.
  final String page;
  final String route;
}

List<SettingsSearchEntry> settingsSearchIndex(BuildContext context) {
  final l = context.l10n;
  SettingsSearchEntry e(String title, String page, String route) =>
      SettingsSearchEntry(title, page, route);
  return [
    e(l.settingsAccount, l.settingsAccount, AppRoutes.accountSettings),
    e(l.accountEmail, l.settingsAccount, AppRoutes.accountSettings),
    e(l.accountPassword, l.settingsAccount, AppRoutes.accountSettings),
    e(l.accountLinkedAccounts, l.settingsAccount, AppRoutes.accountSettings),
    e(l.accountSignOutAll, l.settingsAccount, AppRoutes.accountSettings),
    e(l.accountDelete, l.settingsAccount, AppRoutes.accountSettings),
    e(l.settingsProfile, l.settingsProfile, AppRoutes.profileSettings),
    e(l.profileUsername, l.settingsProfile, AppRoutes.profileSettings),
    e(l.profilePhoto, l.settingsProfile, AppRoutes.profileSettings),
    e(l.profileBio, l.settingsProfile, AppRoutes.profileSettings),
    e(l.achievementsTitle, l.settingsProfile, AppRoutes.achievements),
    e(l.settingsLanguage, l.settingsLanguage, AppRoutes.languageSettings),
    e(l.settingsAppearance, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.appearanceTheme, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.appearanceTextSize, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.appearanceNavigation, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.appearanceHomeList, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.appearanceReduceMotion, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.appearanceTexture, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.regionalDate, l.settingsAppearance, AppRoutes.appearanceSettings),
    e(l.settingsAccessibility, l.settingsAccessibility, AppRoutes.accessibilitySettings),
    e(l.appearanceDyslexiaFont, l.settingsAccessibility, AppRoutes.accessibilitySettings),
    e(l.accessibilityColorBlind, l.settingsAccessibility, AppRoutes.accessibilitySettings),
    e(l.accessibilityHighContrast, l.settingsAccessibility, AppRoutes.accessibilitySettings),
    e(l.settingsGameplay, l.settingsGameplay, AppRoutes.gameplaySettings),
    e(l.gameplayAnimation, l.settingsGameplay, AppRoutes.gameplaySettings),
    e(l.rollHistory, l.settingsGameplay, AppRoutes.gameplaySettings),
    e(l.achievementsSwitch, l.settingsGameplay, AppRoutes.gameplaySettings),
    e(l.regionalLength, l.settingsGameplay, AppRoutes.gameplaySettings),
    e(l.regionalWeight, l.settingsGameplay, AppRoutes.gameplaySettings),
    e(l.settingsNotifications, l.settingsNotifications, AppRoutes.notificationSettings),
    e(l.notifyWhatsNew, l.settingsNotifications, AppRoutes.notificationSettings),
    e(l.gameplayVibration, l.settingsNotifications, AppRoutes.vibrationSettings),
    e(l.gameplaySounds, l.settingsNotifications, AppRoutes.soundSettings),
    e(l.notifyPush, l.settingsNotifications, AppRoutes.notificationSettings),
    e(l.settingsDataPrivacy, l.settingsDataPrivacy, AppRoutes.dataPrivacySettings),
    e(l.dataPrivacyPolicy, l.settingsDataPrivacy, AppRoutes.dataPrivacySettings),
    e(l.dataExport, l.settingsDataPrivacy, AppRoutes.dataPrivacySettings),
    e(l.dataWhatWeStore, l.settingsDataPrivacy, AppRoutes.dataPrivacySettings),
    e(l.dataClearCache, l.settingsDataPrivacy, AppRoutes.dataPrivacySettings),
    e(l.dataTerms, l.settingsDataPrivacy, AppRoutes.dataPrivacySettings),
    e(l.dataPermissions, l.dataPermissions, AppRoutes.permissionsSettings),
    e(l.permissionsOpenDevice, l.dataPermissions, AppRoutes.permissionsSettings),
    e(l.permissionsCamera, l.dataPermissions, AppRoutes.permissionsSettings),
    e(l.permissionsVibration, l.dataPermissions, AppRoutes.permissionsSettings),
    e(l.settingsInformation, l.settingsInformation, AppRoutes.informationSettings),
    e(l.infoFaq, l.settingsInformation, AppRoutes.informationSettings),
    e(l.infoContact, l.settingsInformation, AppRoutes.informationSettings),
    e(l.supportSecurity, l.settingsInformation, AppRoutes.informationSettings),
    e(l.infoCredits, l.settingsInformation, AppRoutes.informationSettings),
  ];
}

/// Toglie maiuscole e accenti per confrontare ("Accessibilità" = "accessibilita").
String normalizeForSearch(String text) {
  const from = 'àáâäèéêëìíîïòóôöùúûü';
  const to = 'aaaaeeeeiiiioooouuuu';
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString().trim();
}

/// Voci che contengono [query] nel nome o nel nome della pagina.
List<SettingsSearchEntry> searchSettings(
    List<SettingsSearchEntry> index, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return const [];
  return [
    for (final entry in index)
      if (normalizeForSearch(entry.title).contains(q) ||
          normalizeForSearch(entry.page).contains(q))
        entry,
  ];
}
