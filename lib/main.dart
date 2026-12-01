// Avvio dell'app: Firebase, controllo "Rimani connesso", poi l'interfaccia.
// Nei log non vanno mai email, codici utente o altri dati personali.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'features/auth/data/remember_me_startup.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await applyRememberMeAtStartup(FirebaseAuth.instance);
  runApp(
    const ProviderScope(
      child: AtlasLanternApp(),
    ),
  );
}
