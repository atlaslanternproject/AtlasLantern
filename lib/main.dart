// Avvio dell'app: Firebase, controllo "Rimani connesso", lingua e Aspetto salvati, poi l'interfaccia.
// Lingua e Aspetto si leggono PRIMA di runApp: l'app si apre già come l'utente l'ha scelta.
// Nei log non vanno mai email, codici utente o altri dati personali.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/firebase/app_check_startup.dart';
import 'core/licenses/app_licenses.dart';
import 'features/auth/data/auth_language.dart';
import 'features/auth/data/remember_me_startup.dart';
import 'features/settings/data/local_settings_storage.dart';
import 'features/settings/provider/appearance_provider.dart';
import 'features/settings/provider/gameplay_provider.dart';
import 'features/settings/provider/notification_provider.dart';
import 'features/settings/provider/language_provider.dart';
import 'features/settings/provider/feedback_provider.dart';
import 'features/settings/provider/regional_provider.dart';
import 'firebase_options.dart';
import 'features/auth/data/google_redirect_startup.dart';
import 'features/auth/data/google_web_mode.dart';
import 'features/auth/data/discord_redirect_startup.dart';
import 'compendium/providers/compendium_choices_providers.dart';
import 'features/mascot/provider/mascot_provider.dart';
import 'features/home/provider/last_page_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Licenze aggiunte a mano (dadi 3D, Lexend) per Impostazioni > Informazioni > Licenze.
  registerAppLicenses();
  await Firebase.initializeApp(
    // Sul sito da telefono il dominio di accesso è quello del sito (google_web_mode.dart).
    options: withSiteAuthDomain(DefaultFirebaseOptions.currentPlatform),
  );
  // App Check: spento finché non c'è la chiave del sito (app_check_startup.dart).
  await startAppCheck();
  // Prima il ritorno da Google (sito da telefono), poi "Rimani connesso":
  // chi torna adesso da Google non va fatto uscire (google_redirect_startup.dart).
  // Stesso per il ritorno da Discord (discord_redirect_startup.dart).
  final backFromGoogle = await finishGoogleRedirectAtStartup(FirebaseAuth.instance);
  final backFromDiscord =
      await finishDiscordRedirectAtStartup(FirebaseAuth.instance, Uri.base);
  if (!backFromGoogle && !backFromDiscord) {
    await applyRememberMeAtStartup(FirebaseAuth.instance);
  }
  final storage = LocalSettingsStorage();
  final language = await loadSavedLanguage(storage);
  await syncAuthLanguage(language.languageCode); // email di Firebase nella lingua dell'app
  final appearance = await loadSavedAppearance(storage);
  final regional = await loadSavedRegional(storage);
  final gameplay = await loadSavedGameplay(storage);
  final notifications = await loadSavedNotifications(storage);
  final feedback = await loadSavedFeedback(storage);
  final mascot = await loadSavedMascot(storage);
  final compendiumChoices = await loadSavedCompendiumChoices(storage);
  final compendiumHistory = await loadSavedCompendiumHistory(storage);
  final lastPage = await loadSavedLastPage(storage);
  runApp(
    ProviderScope(
      overrides: [
        initialLanguageProvider.overrideWithValue(language),
        initialAppearanceProvider.overrideWithValue(appearance),
        initialRegionalProvider.overrideWithValue(regional),
        initialGameplayProvider.overrideWithValue(gameplay),
        initialNotificationProvider.overrideWithValue(notifications),
        initialFeedbackProvider.overrideWithValue(feedback),
        initialMascotProvider.overrideWithValue(mascot),
        initialCompendiumChoicesProvider.overrideWithValue(compendiumChoices),
        initialCompendiumHistoryProvider.overrideWithValue(compendiumHistory),
        initialLastPageProvider.overrideWithValue(lastPage),
      ],
      child: const AtlasLanternApp(),
    ),
  );
}
