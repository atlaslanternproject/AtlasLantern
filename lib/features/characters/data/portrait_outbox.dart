// PERSONAGGI — ritratti IN ATTESA di andare online (30/12/2026): un'immagine da caricare o un
// ritratto da togliere, per codice del personaggio. Sta sul dispositivo finché il server non ha
// risposto, quindi un caricamento fallito non perde niente e si può riprovare.
// - Un'immagine parte solo se il personaggio è DAVVERO sul server (isOnServer): prima di Conferma,
//   o se il server lo ha rifiutato, non si carica niente.
// - [flush] riprova tutto: all'apertura dell'elenco, dopo Conferma, con "Riprova".
// - All'uscita dall'account sparisce con gli altri dati del dispositivo (device_wipe.dart); prima
//   l'app avvisa (hasPendingPortraits in auth_controller.dart).
// Con FeatureFlags.characterPortraitsEnabled spento resta vuoto e non chiama nessuno.
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/error_description.dart';
import '../providers/character_providers.dart';
import '../providers/portrait_providers.dart';

/// Chiave nella memoria del dispositivo.
const String portraitOutboxKey = 'portrait.outbox.v1';

class PortraitOutboxState {
  const PortraitOutboxState([this.items = const {}, this.failed = const {}]);

  /// Codice del personaggio → immagine da caricare; null = ritratto da togliere.
  final Map<String, Uint8List?> items;

  /// Tentativi non riusciti (si mostra "Riprova").
  final Set<String> failed;
}

/// Ci sono immagini non ancora online? (Avviso prima di uscire dall'account.)
Future<bool> hasPendingPortraits() async =>
    _decode((await SharedPreferences.getInstance()).getString(portraitOutboxKey)).values.any((v) => v != null);

Map<String, Uint8List?> _decode(String? raw) {
  try {
    if (raw == null) return {};
    return {for (final e in (jsonDecode(raw) as Map<String, Object?>).entries) e.key: e.value == null ? null : base64Decode(e.value! as String)};
  } catch (_) {
    return {}; // dati rovinati: non bloccano l'app
  }
}

class PortraitOutbox extends Notifier<PortraitOutboxState> {
  Future<void>? _running;
  late Future<void> loaded;

  @override
  PortraitOutboxState build() {
    loaded = _load();
    return const PortraitOutboxState();
  }

  Future<void> _load() async {
    if (!ref.read(portraitsEnabledProvider)) return;
    final saved = _decode((await SharedPreferences.getInstance()).getString(portraitOutboxKey));
    if (!ref.mounted || saved.isEmpty) return;
    state = PortraitOutboxState({...saved, ...state.items}, state.failed);
    unawaited(flush());
  }

  Future<void> _set(Map<String, Uint8List?> items, Set<String> failed) async {
    state = PortraitOutboxState(items, failed.intersection(items.keys.toSet()));
    final prefs = await SharedPreferences.getInstance();
    if (items.isEmpty) {
      await prefs.remove(portraitOutboxKey);
    } else {
      await prefs.setString(portraitOutboxKey, jsonEncode({for (final e in items.entries) e.key: e.value == null ? null : base64Encode(e.value!)}));
    }
  }

  /// Mette da parte [jpeg] per [id] (null = da togliere), senza ancora mandarlo.
  Future<void> hold(String id, Uint8List? jpeg) => _set({...state.items, id: jpeg}, {...state.failed}..remove(id));

  /// Dimentica [id] (personaggio rifiutato dal server).
  Future<void> drop(String id) async {
    if (state.items.containsKey(id)) await _set({...state.items}..remove(id), state.failed);
  }

  /// Cambia ([jpeg]) o toglie (null) il ritratto di un personaggio già salvato.
  Future<void> put(String id, Uint8List? jpeg) async {
    try {
      await hold(id, jpeg);
    } catch (_) {
      // Memoria del dispositivo piena: si prova lo stesso a mandarlo da qui.
    }
    await flush();
  }

  /// "Riprova": l'avviso sparisce mentre si riprova.
  Future<void> retry() {
    state = PortraitOutboxState(state.items);
    return flush();
  }

  /// Manda ciò che aspetta. Una sola volta per volta; ciò che arriva nel frattempo parte subito dopo.
  Future<void> flush() => _running ??= _flush().whenComplete(() => _running = null);

  Future<void> _flush() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || !ref.read(portraitsEnabledProvider)) return;
    final tried = <String, Uint8List?>{};
    while (true) {
      final next = state.items.entries.where((e) => !tried.containsKey(e.key) || !identical(tried[e.key], e.value)).firstOrNull;
      if (next == null) return;
      tried[next.key] = next.value;
      await _send(uid, next.key, next.value);
      if (!ref.mounted) return;
    }
  }

  Future<void> _send(String uid, String id, Uint8List? jpeg) async {
    final portraits = ref.read(portraitRepositoryProvider);
    try {
      if (jpeg == null) {
        await portraits.delete(uid, id);
      } else if (await ref.read(characterRepositoryProvider).isOnServer(uid, id)) {
        await portraits.upload(uid, id, jpeg);
      }
      if (!ref.mounted) return;
      await ref.read(portraitRefreshProvider)(id);
      // Se nel frattempo è stata scelta un'altra immagine, quella resta in attesa.
      if (ref.mounted && identical(state.items[id], jpeg)) await drop(id);
    } catch (e) {
      debugPrint('RITRATTO PERSONAGGIO ERRORE: ${describeError(e)}');
      if (ref.mounted) state = PortraitOutboxState(state.items, {...state.failed, id});
    }
  }
}

final portraitOutboxProvider = NotifierProvider<PortraitOutbox, PortraitOutboxState>(PortraitOutbox.new);
