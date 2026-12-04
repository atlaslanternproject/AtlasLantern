// Lingua delle email di Firebase (verifica, password dimenticata, cambio email):
// la stessa dell'app (04/12/2026). Si chiama all'avvio (main.dart) e quando si cambia
// lingua (language_settings_page.dart). Senza Firebase (prove automatiche) non fa nulla.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

Future<void> syncAuthLanguage(String languageCode) async {
  try {
    await FirebaseAuth.instance.setLanguageCode(languageCode);
  } catch (e) {
    debugPrint('Lingua delle email non impostata: ${e.runtimeType}');
  }
}
