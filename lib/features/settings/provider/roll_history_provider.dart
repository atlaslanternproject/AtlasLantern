// Storico dei tiri (Gameplay, 03/12/2026): ultimi [maxRollHistory] tiri, il più
// recente per primo, salvati SOLO sul dispositivo (chiave rollHistory.v1, mai sul
// server). "Cancella storico" lo svuota. Ripristina impostazioni NON lo cancella.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/roll_history_entry.dart';
import 'settings_provider.dart';

const String rollHistoryStorageKey = 'rollHistory.v1';

/// Quanti tiri si tengono (se serve più spazio: cambiare qui).
const int maxRollHistory = 50;

final rollHistoryProvider =
    NotifierProvider<RollHistoryController, List<RollHistoryEntry>>(
  RollHistoryController.new,
);

class RollHistoryController extends Notifier<List<RollHistoryEntry>> {
  @override
  List<RollHistoryEntry> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final raw = await ref.read(localSettingsStorageProvider).readString(rollHistoryStorageKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw);
      if (list is! List) return;
      final saved = list.map(RollHistoryEntry.fromMap).whereType<RollHistoryEntry>();
      // I tiri fatti mentre si leggeva restano in cima.
      state = [...state, ...saved].take(maxRollHistory).toList();
    } on FormatException {
      return;
    }
  }

  Future<void> add(RollHistoryEntry entry) async {
    state = [entry, ...state].take(maxRollHistory).toList();
    await _save();
  }

  Future<void> clear() async {
    state = const [];
    await _save();
  }

  Future<void> _save() => ref.read(localSettingsStorageProvider).writeString(
        rollHistoryStorageKey,
        jsonEncode(state.map((e) => e.toMap()).toList()),
      );
}
