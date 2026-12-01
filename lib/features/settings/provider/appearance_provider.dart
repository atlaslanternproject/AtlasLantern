// Stato delle preferenze "Aspetto", salvate sul dispositivo (chiave appearance.v1).
// Lette in main.dart PRIMA di aprire l'app (niente scatto di testo o tema all'avvio),
// come la lingua. Ogni modifica vale subito per tutta l'app (app.dart).
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_settings_storage.dart';
import '../domain/appearance_settings.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero le scelte).
const String appearanceStorageKey = 'appearance.v1';

Future<AppearanceSettings> loadSavedAppearance(
  LocalSettingsStorage storage,
) async {
  final raw = await storage.readString(appearanceStorageKey);
  if (raw == null) return const AppearanceSettings();
  try {
    return AppearanceSettings.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  } on FormatException {
    return const AppearanceSettings();
  }
}

/// Preferenze lette all'avvio; main.dart la sostituisce con quelle salvate.
final initialAppearanceProvider =
    Provider<AppearanceSettings>((ref) => const AppearanceSettings());

final appearanceProvider =
    NotifierProvider<AppearanceController, AppearanceSettings>(
  AppearanceController.new,
);

class AppearanceController extends Notifier<AppearanceSettings> {
  @override
  AppearanceSettings build() => ref.read(initialAppearanceProvider);

  Future<void> update(AppearanceSettings value) async {
    state = value;
    await ref
        .read(localSettingsStorageProvider)
        .writeString(appearanceStorageKey, jsonEncode(value.toMap()));
  }
}
