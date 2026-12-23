// Avvio dell'app: Firebase, controllo "Rimani connesso", lingua e Aspetto salvati, poi l'interfaccia.
// Lingua e Aspetto si leggono PRIMA di runApp: l'app si apre già come l'utente l'ha scelta.
// Nei log non vanno mai email, codici utente o altri dati personali.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'app/restartable_app.dart';
import 'app/startup_overrides.dart';
import 'core/firebase/app_check_startup.dart';
import 'core/firebase/firestore_offline.dart';
import 'core/licenses/app_licenses.dart';
import 'core/offline/site_offline.dart';
import 'features/auth/data/auth_language.dart';
import 'features/auth/data/remember_me_startup.dart';
import 'features/settings/data/local_settings_storage.dart';
import 'features/settings/provider/language_provider.dart';
import 'firebase_options.dart';
import 'features/auth/data/google_redirect_startup.dart';
import 'features/auth/data/google_web_mode.dart';
import 'features/auth/data/discord_redirect_startup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Licenze aggiunte a mano (dadi 3D, Lexend) per Impostazioni > Informazioni > Licenze.
  registerAppLicenses();
  await Firebase.initializeApp(
    // Sul sito da telefono il dominio di accesso è quello del sito (google_web_mode.dart).
    options: withSiteAuthDomain(DefaultFirebaseOptions.currentPlatform),
  );
  // Copia dei dati sul dispositivo, anche sul sito e in più schede (F5.2): PRIMA di ogni lettura.
  enableFirestoreOffline(FirebaseFirestore.instance);
  // Se all'ultima uscita la copia non si era svuotata (altre schede aperte): si riprova ora.
  await retryPendingCacheClear(FirebaseFirestore.instance.clearPersistence);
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
  // Valori salvati (app/startup_overrides.dart); RestartableApp riparte pulita dopo l'uscita.
  runApp(RestartableApp(overrides: await loadStartupOverrides()));
  // Sito senza connessione (23/12/2026): dopo l'avvio, l'elenco dei file da tenere pronti
  // (core/offline/site_offline.dart). Fuori dal sito non fa niente.
  WidgetsBinding.instance.addPostFrameCallback((_) => Future.delayed(const Duration(seconds: 3), startSiteOffline));
}
