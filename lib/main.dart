// Avvio dell'app: Firebase, controllo "Rimani connesso", lingua salvata, poi l'interfaccia.
// La lingua si legge PRIMA di runApp: così l'app si apre già nella lingua giusta.
// Nei log non vanno mai email, codici utente o altri dati personali.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/licenses/app_licenses.dart';
import 'features/auth/data/remember_me_startup.dart';
import 'features/settings/data/local_settings_storage.dart';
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
  final language = await loadSavedLanguage(LocalSettingsStorage());
  runApp(
    ProviderScope(
      overrides: [
        initialLanguageProvider.overrideWithValue(language),
      ],
      child: const AtlasLanternApp(),
    ),
  );
}
