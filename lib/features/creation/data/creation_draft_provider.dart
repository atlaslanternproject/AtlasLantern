// CREAZIONE GUIDATA — la bozza si salva da sola SOLO su questo dispositivo (SharedPreferences),
// mai sull'account né su Firebase (scelta del 29/12/2026): niente regole Firestore nuove e
// niente personaggi a metà sul server. Si perde cancellando i dati del browser o dell'app
// (lo dice la frase sotto i passi).
// - Le scelte si salvano subito; mentre si SCRIVE un testo ([updateLater]) si salva dopo una
//   breve pausa, e comunque quando si cambia passo, si esce o l'app va in secondo piano.
// - Una bozza illeggibile si scarta e si riparte da zero (mai un errore che blocca).
import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/creation_draft.dart';
import '../domain/creation_draft_codec.dart';

/// Chiave nella memoria del dispositivo. La lettura è tollerante: i campi nuovi non chiedono una
/// chiave nuova (una bozza vecchia si legge ancora).
const String creationDraftKey = 'creation.draft.v1';

/// Pausa prima di salvare mentre si scrive.
const Duration draftTypingPause = Duration(milliseconds: 600);

class CreationDraftNotifier extends Notifier<CreationDraft> {
  Timer? _timer;

  /// La bozza salvata è stata letta (prima non si sa se ce n'è una).
  late Future<void> loaded;

  @override
  CreationDraft build() {
    final life = AppLifecycleListener(onInactive: flush, onHide: flush, onPause: flush);
    ref.onDispose(() {
      life.dispose();
      _timer?.cancel();
    });
    loaded = _load();
    return const CreationDraft();
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(creationDraftKey);
    CreationDraft? saved;
    try {
      if (raw != null) saved = draftFromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      saved = null; // bozza rovinata: si riparte da zero
    }
    if (!ref.mounted) return;
    // Se nel frattempo si è già scelto qualcosa, vince la scelta nuova.
    if (saved != null && state.isEmpty && state.step == 0) state = saved;
  }

  /// Cambia la bozza e la salva subito.
  Future<void> update(CreationDraft Function(CreationDraft d) change) async {
    state = change(state);
    _timer?.cancel();
    _timer = null;
    await _save();
  }

  /// Cambia la bozza e la salva dopo una pausa (mentre si scrive).
  void updateLater(CreationDraft Function(CreationDraft d) change) {
    state = change(state);
    _timer?.cancel();
    _timer = Timer(draftTypingPause, flush);
  }

  /// Salva ora ciò che aspettava.
  Future<void> flush() async {
    if (_timer == null) return;
    _timer!.cancel();
    _timer = null;
    await _save();
  }

  Future<void> _save() async {
    final json = jsonEncode(draftToJson(state));
    await (await SharedPreferences.getInstance()).setString(creationDraftKey, json);
  }

  Future<void> clear() async {
    _timer?.cancel();
    _timer = null;
    state = const CreationDraft();
    await (await SharedPreferences.getInstance()).remove(creationDraftKey);
  }
}

final creationDraftProvider = NotifierProvider<CreationDraftNotifier, CreationDraft>(CreationDraftNotifier.new);
