// COMPENDIO — stato delle scelte e della cronologia (Q11-3, 08/12/2026):
// - compendiumChoicesProvider: vista, ordinamento, scheda, filtri, preferiti; salvati
//   sul dispositivo (compendium.choices.v1) e, con un accesso, sull'account (lo fa
//   account_preferences_sync.dart, campo "compendium");
// - compendiumHistoryProvider: aperti di recente, voci viste (NEW), voci aperte; SOLO
//   sul dispositivo (compendium.history.v1).
// Entrambi letti in main.dart prima di aprire l'app, come le altre preferenze.
// - shownFavoritesProvider / shownHistoryProvider (22/12/2026): quelli da MOSTRARE; per
//   l'OSPITE vuoti (se ne restano sul dispositivo sono di un account uscito).
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/guest_provider.dart';
import '../../features/settings/data/local_settings_storage.dart';
import '../../features/settings/provider/settings_provider.dart';
import '../domain/compendium_choices.dart';
import '../domain/compendium_entry.dart';

/// Chiavi del salvataggio (non cambiarle: si perderebbero le scelte).
const String compendiumChoicesKey = 'compendium.choices.v1';
const String compendiumHistoryKey = 'compendium.history.v1';

Future<Map<String, dynamic>?> _read(LocalSettingsStorage s, String key) async {
  final raw = await s.readString(key);
  if (raw == null) return null;
  try {
    final v = jsonDecode(raw);
    return v is Map<String, dynamic> ? v : null;
  } on FormatException {
    return null;
  }
}

Future<CompendiumChoices> loadSavedCompendiumChoices(LocalSettingsStorage s) async =>
    CompendiumChoices.fromMap(await _read(s, compendiumChoicesKey));

Future<CompendiumHistory> loadSavedCompendiumHistory(LocalSettingsStorage s) async =>
    CompendiumHistory.fromMap(await _read(s, compendiumHistoryKey));

final initialCompendiumChoicesProvider = Provider<CompendiumChoices>((ref) => const CompendiumChoices());
final initialCompendiumHistoryProvider = Provider<CompendiumHistory>((ref) => const CompendiumHistory());

final compendiumChoicesProvider = NotifierProvider<CompendiumChoicesController, CompendiumChoices>(
  CompendiumChoicesController.new,
);

class CompendiumChoicesController extends Notifier<CompendiumChoices> {
  @override
  CompendiumChoices build() => ref.read(initialCompendiumChoicesProvider);

  Future<void> update(CompendiumChoices value) async {
    if (value == state) return;
    state = value;
    await ref.read(localSettingsStorageProvider).writeString(compendiumChoicesKey, jsonEncode(value.toMap()));
  }

  Future<void> toggleFavorite(String id) => update(state.toggleFavorite(id));
}

/// Preferiti da mostrare (ospite: nessuno).
final shownFavoritesProvider = Provider<Set<String>>((ref) => ref.watch(isGuestProvider)
    ? const <String>{}
    : ref.watch(compendiumChoicesProvider.select((c) => c.favorites)));

/// Aperti di recente e voci già viste da mostrare (ospite: niente, quindi niente NEW).
final shownHistoryProvider = Provider<CompendiumHistory>(
    (ref) => ref.watch(isGuestProvider) ? const CompendiumHistory() : ref.watch(compendiumHistoryProvider));

final compendiumHistoryProvider = NotifierProvider<CompendiumHistoryController, CompendiumHistory>(
  CompendiumHistoryController.new,
);

class CompendiumHistoryController extends Notifier<CompendiumHistory> {
  @override
  CompendiumHistory build() => ref.read(initialCompendiumHistoryProvider);

  Future<void> _save(CompendiumHistory value) async {
    state = value;
    await ref.read(localSettingsStorageProvider).writeString(compendiumHistoryKey, jsonEncode(value.toMap()));
  }

  /// Primo avvio del compendio: niente NEW sulle voci di oggi.
  Future<void> baseline(Iterable<CompendiumEntry> all) async {
    if (state.seen.isNotEmpty) return;
    await _save(state.baseline(all));
  }

  Future<void> open(CompendiumEntry e) => _save(state.open(e));

  /// Dopo l'eliminazione dell'account.
  Future<void> clear() => _save(const CompendiumHistory());
}
