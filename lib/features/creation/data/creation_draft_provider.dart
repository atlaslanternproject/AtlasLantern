// CREAZIONE GUIDATA — la bozza si salva da sola SOLO su questo dispositivo (SharedPreferences),
// mai sull'account né su Firebase (scelta del 29/12/2026): niente regole Firestore nuove e
// niente personaggi a metà sul server. Si perde cancellando i dati del browser o dell'app
// (lo dice la frase sotto i passi). "Ricomincia" la cancella.
// Una bozza illeggibile si scarta e si riparte da zero (mai un errore che blocca).
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/creation_draft.dart';

/// Chiave nella memoria del dispositivo (se cambia la forma della bozza: nuova versione qui).
const String creationDraftKey = 'creation.draft.v1';

class CreationDraftNotifier extends Notifier<CreationDraft> {
  @override
  CreationDraft build() {
    _load();
    return const CreationDraft();
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(creationDraftKey);
    CreationDraft? saved;
    try {
      if (raw != null) saved = CreationDraft.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      saved = null; // bozza rovinata: si riparte da zero
    }
    // Se nel frattempo si è già scelto qualcosa, vince la scelta nuova.
    if (saved != null && state.isEmpty && state.step == 0) state = saved;
  }

  /// Cambia la bozza e la salva subito.
  Future<void> update(CreationDraft Function(CreationDraft d) change) async {
    state = change(state);
    await (await SharedPreferences.getInstance()).setString(creationDraftKey, jsonEncode(state.toJson()));
  }

  Future<void> clear() async {
    state = const CreationDraft();
    await (await SharedPreferences.getInstance()).remove(creationDraftKey);
  }
}

final creationDraftProvider = NotifierProvider<CreationDraftNotifier, CreationDraft>(CreationDraftNotifier.new);
