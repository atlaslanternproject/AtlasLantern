// Avvio dell'app: Firebase, controllo "Rimani connesso", lingua e Aspetto salvati, poi l'interfaccia.
// Lingua e Aspetto si leggono PRIMA di runApp: l'app si apre già come l'utente l'ha scelta.
// Nei log non vanno mai email, codici utente o altri dati personali.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/licenses/app_licenses.dart';
import 'features/auth/data/remember_me_startup.dart';
import 'features/settings/data/local_settings_storage.dart';
import 'features/settings/provider/appearance_provider.dart';
import 'features/settings/provider/language_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Licenze aggiunte a mano (dadi 3D, Lexend) per Impostazioni > Informazioni > Licenze.
  registerAppLicenses();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await applyRememberMeAtStartup(FirebaseAuth.instance);
  final storage = LocalSettingsStorage();
  final language = await loadSavedLanguage(storage);
  final appearance = await loadSavedAppearance(storage);
  runApp(
    ProviderScope(
      overrides: [
        initialLanguageProvider.overrideWithValue(language),
        initialAppearanceProvider.overrideWithValue(appearance),
      ],
      child: const AtlasLanternApp(),
    ),
  );
}
