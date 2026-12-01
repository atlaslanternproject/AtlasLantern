// Lingua dell'app scelta dall'utente (solo Italiano ed English), salvata sul dispositivo.
// Viene letta in main.dart PRIMA di aprire l'app (niente scatto da una lingua all'altra)
// e passata qui con initialLanguageProvider.
// Se si aggiunge una lingua: aggiungerla in supportedLanguageCodes e creare app_xx.arb.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_settings_storage.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio sul dispositivo (non cambiarla: si perderebbe la scelta).
const String languageStorageKey = 'app_language';

/// Lingue disponibili; la prima è quella predefinita.
const List<String> supportedLanguageCodes = ['it', 'en'];

/// Lingua da un codice salvato; se manca o non è supportato → italiano.
Locale localeFromCode(String? code) {
  final valid = supportedLanguageCodes.contains(code);
  return Locale(valid ? code! : supportedLanguageCodes.first);
}

/// Legge la lingua salvata (si usa in main.dart prima di avviare l'app).
Future<Locale> loadSavedLanguage(LocalSettingsStorage storage) async {
  return localeFromCode(await storage.readString(languageStorageKey));
}

/// Lingua letta all'avvio; main.dart la sostituisce con quella salvata.
final initialLanguageProvider = Provider<Locale>((ref) => localeFromCode(null));

final languageProvider = NotifierProvider<LanguageController, Locale>(
  LanguageController.new,
);

class LanguageController extends Notifier<Locale> {
  @override
  Locale build() => ref.read(initialLanguageProvider);

  Future<void> setLanguage(String code) async {
    state = localeFromCode(code);
    await ref
        .read(localSettingsStorageProvider)
        .writeString(languageStorageKey, state.languageCode);
  }
}
