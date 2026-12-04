// Lingua dell'app scelta dall'utente (solo Italiano ed English), salvata sul dispositivo.
// Viene letta in main.dart PRIMA di aprire l'app (niente scatto da una lingua all'altra)
// e passata qui con initialLanguageProvider.
// Se si aggiunge una lingua: aggiungerla in supportedLanguageCodes e creare app_xx.arb.
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_settings_storage.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio sul dispositivo (non cambiarla: si perderebbe la scelta).
const String languageStorageKey = 'app_language';

/// Lingue disponibili.
const List<String> supportedLanguageCodes = ['it', 'en'];

/// Lingua usata se quella chiesta non c'è (decisione del 04/12/2026: inglese).
const String fallbackLanguageCode = 'en';

/// Lingua da un codice; se manca o non è supportato → inglese.
Locale localeFromCode(String? code) {
  final valid = supportedLanguageCodes.contains(code);
  return Locale(valid ? code! : fallbackLanguageCode);
}

/// Lingua all'avvio (main.dart, prima di aprire l'app): quella scelta e salvata;
/// al primo avvio quella del dispositivo se è italiano o inglese, altrimenti inglese.
/// [deviceCode] serve ai test; di solito è la lingua del dispositivo.
Future<Locale> loadSavedLanguage(LocalSettingsStorage storage, {String? deviceCode}) async {
  final saved = await storage.readString(languageStorageKey);
  return localeFromCode(saved ?? deviceCode ?? PlatformDispatcher.instance.locale.languageCode);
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
