// Sincronizza le preferenze con l'account (decisione del 04/12/2026, punto A7).
// Cosa va sull'account e cosa resta sul dispositivo: domain/account_preferences.dart.
// - All'accesso: UNA lettura di players/{uid}/settings/preferences. Se esiste, le
//   scelte salvate sull'account sostituiscono quelle del dispositivo; se non esiste,
//   si caricano quelle del dispositivo (prima volta).
// - Quando cambi una scelta: UNA scrittura dell'intero documento, 2 secondi dopo
//   l'ultima modifica (più modifiche di fila = una sola scrittura). Costi: COSTI.md.
// - Dal vivo (08/12/2026, punto G6): dopo la prima lettura ascolta lo stesso documento;
//   se cambia da un altro dispositivo, le scelte arrivano qui in pochi secondi. Le proprie
//   scritture non tornano indietro (hasPendingWrites) e una modifica locale in attesa
//   vince. Costo: 1 lettura per ogni cambio fatto altrove (COSTI.md).
// - Senza accesso o senza le regole V2: non fa nulla, restano le scelte locali.
// Se le scelte non arrivano su un altro dispositivo: controllare le regole Firestore
// (match /settings/{docId}) e i messaggi "Preferenze account" nella console.
import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../compendium/providers/compendium_choices_providers.dart';
import '../../../core/config/feature_flags.dart';
import '../../auth/data/auth_language.dart';
import '../../auth/providers/access_provider.dart';
import '../domain/account_preferences.dart';
import '../provider/appearance_provider.dart';
import '../provider/gameplay_provider.dart';
import '../provider/language_provider.dart';
import '../provider/notification_provider.dart';
import '../provider/regional_provider.dart';
import '../provider/settings_provider.dart';

/// Attesa dopo l'ultima modifica prima di scrivere (cambiare qui se serve).
const Duration preferencesWriteDelay = Duration(seconds: 2);

/// Lettura e scrittura del documento (sostituibile nelle prove automatiche).
abstract class PreferencesRemote {
  Future<Map<String, dynamic>?> read(String uid);
  Future<void> write(String uid, Map<String, Object> data);

  /// Cambi fatti da altri dispositivi dopo la prima lettura (vuoto nelle prove).
  Stream<Map<String, dynamic>> changes(String uid) => const Stream.empty();
}

class FirestorePreferencesRemote implements PreferencesRemote {
  DocumentReference<Map<String, dynamic>> _doc(String uid) => FirebaseFirestore.instance
      .collection('players')
      .doc(uid)
      .collection('settings')
      .doc('preferences');

  @override
  Future<Map<String, dynamic>?> read(String uid) async => (await _doc(uid).get()).data();

  @override
  Future<void> write(String uid, Map<String, Object> data) =>
      _doc(uid).set({...data, 'updatedAt': FieldValue.serverTimestamp()});

  @override
  Stream<Map<String, dynamic>> changes(String uid) => _doc(uid)
      .snapshots()
      .skip(1) // la prima è uguale alla lettura iniziale
      .where((s) => !s.metadata.hasPendingWrites && s.data() != null)
      .map((s) => s.data()!);
}

final preferencesRemoteProvider =
    Provider<PreferencesRemote>((ref) => FirestorePreferencesRemote());

/// uid dell'account collegato (null = nessun accesso). Si aggiorna solo se cambia l'utente.
final preferencesUidProvider =
    Provider<String?>((ref) => ref.watch(userChangesProvider.select((u) => u.value?.uid)));

/// Da "guardare" in app.dart: vive finché c'è un accesso.
final accountPreferencesSyncProvider = Provider<void>((ref) {
  final uid = ref.watch(preferencesUidProvider);
  if (uid == null || !FeatureFlags.accountRulesV2Published) return;
  final remote = ref.read(preferencesRemoteProvider);
  Timer? timer;
  var ready = false; // le modifiche si scrivono solo dopo la prima lettura
  var disposed = false;
  String? lastSynced; // ultimo documento letto o scritto (evita scritture inutili)
  StreamSubscription<Map<String, dynamic>>? live;

  AccountPreferences current() => AccountPreferences(
        appearance: ref.read(appearanceProvider),
        language: ref.read(languageProvider).languageCode,
        regional: ref.read(regionalProvider),
        gameplay: ref.read(gameplayProvider),
        notifications: ref.read(notificationProvider),
        diceMode: ref.read(settingsControllerProvider),
        compendium: ref.read(compendiumChoicesProvider),
      );

  Future<void> upload() async {
    final data = current().toMap();
    final encoded = jsonEncode(data);
    if (disposed || encoded == lastSynced) return;
    lastSynced = encoded;
    try {
      await remote.write(uid, data);
    } catch (e) {
      debugPrint('Preferenze account non salvate: ${e.runtimeType}');
    }
  }

  void changed() {
    if (!ready) return;
    timer?.cancel();
    timer = Timer(preferencesWriteDelay, upload);
  }

  Future<void> apply(AccountPreferences p) async {
    // Documento senza scelte del compendio: restano le locali, e contano come "già
    // sincronizzate" (così ciò che arriva dall'account non si riscrive subito).
    final merged = p.compendium != null
        ? p
        : AccountPreferences(
            appearance: p.appearance,
            language: p.language,
            regional: p.regional,
            gameplay: p.gameplay,
            notifications: p.notifications,
            diceMode: p.diceMode,
            compendium: ref.read(compendiumChoicesProvider),
          );
    lastSynced = jsonEncode(merged.toMap());
    await ref.read(appearanceProvider.notifier).update(p.appearance);
    if (p.language.isNotEmpty) {
      await ref.read(languageProvider.notifier).setLanguage(p.language);
      unawaited(syncAuthLanguage(ref.read(languageProvider).languageCode));
    }
    await ref.read(regionalProvider.notifier).update(p.regional);
    await ref.read(gameplayProvider.notifier).update(p.gameplay);
    await ref.read(notificationProvider.notifier).update(p.notifications);
    await ref.read(settingsControllerProvider.notifier).setDiceMode(p.diceMode);
    // Q11-3: le scelte del compendio solo se il documento le ha (altrimenti restano le
    // locali e alla prossima scrittura vanno sull'account).
    if (p.compendium != null) await ref.read(compendiumChoicesProvider.notifier).update(p.compendium!);
  }

  /// Cambio arrivato da un altro dispositivo.
  Future<void> remoteChanged(Map<String, dynamic> data) async {
    // Modifica locale in attesa di scrittura: vince quella (verrà caricata).
    if (disposed || !ready || (timer?.isActive ?? false)) return;
    final p = AccountPreferences.fromMap(data,
        localNavigation: ref.read(appearanceProvider).navigation);
    if (jsonEncode(p.toMap()) == lastSynced) return; // niente di nuovo
    await apply(p);
  }

  void listenLive() {
    if (disposed) return;
    live = remote.changes(uid).listen(remoteChanged,
        onError: (Object e) => debugPrint('Preferenze account dal vivo: ${e.runtimeType}'));
  }

  Future<void> start() async {
    try {
      final saved = await remote.read(uid);
      if (disposed) return;
      if (saved == null) {
        ready = true;
        await upload(); // prima volta: le scelte del dispositivo vanno sull'account
        listenLive();
        return;
      }
      final local = ref.read(appearanceProvider).navigation;
      await apply(AccountPreferences.fromMap(saved, localNavigation: local));
      ready = true;
      listenLive();
    } catch (e) {
      // Lettura fallita (es. offline): niente scritture in questa sessione, così le
      // scelte del dispositivo non sovrascrivono quelle dell'account.
      debugPrint('Preferenze account non lette: ${e.runtimeType}');
    }
  }

  ref.listen(appearanceProvider, (_, _) => changed());
  ref.listen(languageProvider, (_, _) => changed());
  ref.listen(regionalProvider, (_, _) => changed());
  ref.listen(gameplayProvider, (_, _) => changed());
  ref.listen(notificationProvider, (_, _) => changed());
  ref.listen(settingsControllerProvider, (_, _) => changed());
  ref.listen(compendiumChoicesProvider, (_, _) => changed());
  ref.onDispose(() {
    disposed = true;
    timer?.cancel();
    live?.cancel();
  });
  unawaited(start());
});
