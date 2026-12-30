// PERSONAGGI — l'ultima salita di livello di ogni personaggio, SOLO su questo dispositivo
// (31/12/2026): serve ad "Annulla l'ultima salita" di Modifica (level_up_undo.dart). Si cancella
// uscendo dall'account, come gli altri dati del dispositivo (device_wipe.dart), e quando si annulla.
// Dati rovinati = come se non ci fossero.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/character_limits.dart';
import '../domain/level_up/level_up_undo.dart';

/// Chiave stabile sul dispositivo (non cambiarla).
const String lastLevelStoreKey = 'characters.lastLevelUp.v1';

final lastLevelsProvider = NotifierProvider<LastLevelsController, Map<String, LevelUndo>>(LastLevelsController.new);

class LastLevelsController extends Notifier<Map<String, LevelUndo>> {
  late Future<void> _ready;

  @override
  Map<String, LevelUndo> build() {
    _ready = _load();
    return const {};
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(lastLevelStoreKey);
    if (raw == null || !ref.mounted) return;
    try {
      final json = jsonDecode(raw);
      if (json is Map) state = {for (final e in json.entries) '${e.key}': ?LevelUndo.fromJson(e.value)};
    } on FormatException {
      // Rovinato: si riparte vuoti.
    }
  }

  /// Tiene la salita di [id]; null = dimenticala. Al massimo una per personaggio.
  Future<void> put(String id, LevelUndo? undo) async {
    await _ready;
    if (!ref.mounted) return;
    final next = {for (final e in state.entries) if (e.key != id) e.key: e.value, id: ?undo};
    state = {for (final e in next.entries.skip(next.length > maxCharacters ? next.length - maxCharacters : 0)) e.key: e.value};
    await (await SharedPreferences.getInstance()).setString(lastLevelStoreKey, jsonEncode({for (final e in state.entries) e.key: e.value.toJson()}));
  }
}
