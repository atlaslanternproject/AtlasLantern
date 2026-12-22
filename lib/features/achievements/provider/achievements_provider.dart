// Q11-6 (09/12/2026) — Stato dei TRAGUARDI, salvato SOLO sul dispositivo (chiave
// achievements.v1, come le preferenze di Lucien: nessun dato nuovo su Firestore, nessuna
// regola da cambiare). Gli agganci chiamano unlock():
// - primo 20 naturale: dice_roll_action.dart (tiro di prova in Gameplay);
// - Topo di biblioteca: entry_viewer.dart (voci aperte, CompendiumHistory.opened);
// - guida completata: lucien_guide.dart (ultimo passo della guida iniziale).
// Un traguardo nuovo, con l'interruttore acceso, va nella coda degli avvisi
// (achievementNoticeProvider): Lucien lo annuncia dall'alto (achievement_notice.dart).
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/provider/settings_provider.dart';
import '../domain/achievement.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero i traguardi).
const String achievementsStorageKey = 'achievements.v1';

final achievementsProvider = NotifierProvider<AchievementsController, AchievementState>(
  AchievementsController.new,
);

class AchievementsController extends Notifier<AchievementState> {
  @override
  AchievementState build() {
    _load();
    return const AchievementState();
  }

  Future<void> _load() async {
    final raw = await ref.read(localSettingsStorageProvider).readString(achievementsStorageKey);
    if (raw == null) return;
    try {
      final saved = AchievementState.fromMap(jsonDecode(raw));
      // Quelli ottenuti mentre si leggeva restano.
      state = saved.copyWith(unlocked: {...saved.unlocked, ...state.unlocked});
    } on FormatException {
      return;
    }
  }

  Future<void> _save() => ref
      .read(localSettingsStorageProvider)
      .writeString(achievementsStorageKey, jsonEncode(state.toMap()));

  /// Segna [a] come ottenuto (una volta sola) e, se gli avvisi sono accesi, lo annuncia.
  Future<void> unlock(Achievement a, {DateTime? at}) async {
    if (!a.available || state.has(a)) return;
    state = state.copyWith(unlocked: {...state.unlocked, a: at ?? DateTime.now()});
    if (state.enabled) ref.read(achievementNoticeProvider.notifier).push(a);
    await _save();
  }

  /// Interruttore "Traguardi" (Impostazioni > Gameplay).
  Future<void> setEnabled(bool on) async {
    state = state.copyWith(enabled: on);
    if (!on) ref.read(achievementNoticeProvider.notifier).clear();
    await _save();
  }
}

/// Coda degli avvisi da mostrare (il primo è quello visibile).
final achievementNoticeProvider = NotifierProvider<AchievementNoticeQueue, List<Achievement>>(
  AchievementNoticeQueue.new,
);

class AchievementNoticeQueue extends Notifier<List<Achievement>> {
  @override
  List<Achievement> build() => const [];

  void push(Achievement a) => state = [...state, a];

  /// L'avviso visibile è finito: passa al prossimo.
  void pop() => state = state.isEmpty ? state : state.sublist(1);

  void clear() => state = const [];
}
