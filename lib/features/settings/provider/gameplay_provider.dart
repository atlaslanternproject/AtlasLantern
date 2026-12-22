// Stato delle preferenze "Gameplay" (gameplay_settings.dart), salvate sul
// dispositivo (chiave gameplay.v1) e lette in main.dart prima di aprire l'app,
// come Aspetto e Lingua.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_settings_storage.dart';
import '../domain/gameplay_settings.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero le scelte).
const String gameplayStorageKey = 'gameplay.v1';

Future<GameplaySettings> loadSavedGameplay(LocalSettingsStorage storage) async {
  final raw = await storage.readString(gameplayStorageKey);
  if (raw == null) return const GameplaySettings();
  try {
    return GameplaySettings.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  } on FormatException {
    return const GameplaySettings();
  }
}

final initialGameplayProvider =
    Provider<GameplaySettings>((ref) => const GameplaySettings());

final gameplayProvider = NotifierProvider<GameplayController, GameplaySettings>(
  GameplayController.new,
);

class GameplayController extends Notifier<GameplaySettings> {
  @override
  GameplaySettings build() => ref.read(initialGameplayProvider);

  Future<void> update(GameplaySettings value) async {
    state = value;
    await ref
        .read(localSettingsStorageProvider)
        .writeString(gameplayStorageKey, jsonEncode(value.toMap()));
  }
}
