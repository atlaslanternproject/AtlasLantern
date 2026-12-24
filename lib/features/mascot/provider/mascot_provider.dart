// Stato delle preferenze di Lucien (mascot_settings.dart), salvate sul dispositivo
// (chiave mascot.v1) e lette in main.dart prima di aprire l'app, come Gameplay.
// Qui ci sono anche: chi è l'account per la guida ("una volta per account") e
// la richiesta "Rivedi la guida" da Informazioni.
// 24/12/2026: la chiave mascot.v1 resta anche all'uscita dall'account (core/storage/
// device_wipe.dart, keepOnWipe): prima l'uscita la cancellava e la guida tornava a ogni
// nuovo accesso. Contiene solo codici di account (uid, mai email) e scelte di Lucien.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/access_provider.dart';
import '../../settings/data/local_settings_storage.dart';
import '../../settings/provider/settings_provider.dart';
import '../domain/mascot_settings.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero le scelte).
const String mascotStorageKey = 'mascot.v1';

Future<MascotSettings> loadSavedMascot(LocalSettingsStorage storage) async {
  final raw = await storage.readString(mascotStorageKey);
  if (raw == null) return const MascotSettings();
  try {
    return MascotSettings.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  } on FormatException {
    return const MascotSettings();
  } on TypeError {
    return const MascotSettings();
  }
}

final initialMascotProvider = Provider<MascotSettings>((ref) => const MascotSettings());

final mascotProvider = NotifierProvider<MascotController, MascotSettings>(MascotController.new);

class MascotController extends Notifier<MascotSettings> {
  @override
  MascotSettings build() => ref.read(initialMascotProvider);

  Future<void> _save(MascotSettings value) async {
    state = value;
    await ref.read(localSettingsStorageProvider).writeString(mascotStorageKey, jsonEncode(value.toMap()));
  }

  Future<void> setTips(bool on) => _save(state.copyWith(tips: on));

  Future<void> markTipSeen(String id) => _save(state.copyWith(seenTips: {...state.seenTips, id}));

  /// "Ripristina i suggerimenti": tornano tutti, una volta ciascuno.
  Future<void> resetTips() => _save(state.copyWith(tips: true, seenTips: const {}));

  Future<void> markGuideSeen(String account) =>
      _save(state.copyWith(guideSeenBy: {...state.guideSeenBy, account}));

  /// "Ripristina impostazioni" e dopo l'eliminazione dell'account.
  Future<void> reset() => _save(const MascotSettings());
}

/// Identificativo dell'account per la guida (uid; "local" se non c'è un account).
/// null = account non ancora caricato: in quel momento la guida NON si decide (24/12/2026:
/// prima valeva "local" per un attimo e la guida compariva a chi l'aveva già vista).
final mascotAccountProvider = Provider<String?>(
  (ref) => ref.watch(userChangesProvider.select((u) => u.hasValue ? (u.value?.uid ?? 'local') : null)),
);

/// true = mostrare la guida adesso: prima apertura dell'account o "Rivedi la guida".
final guideRequestProvider = NotifierProvider<GuideRequest, bool>(GuideRequest.new);

class GuideRequest extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;

  void close() => state = false;
}
