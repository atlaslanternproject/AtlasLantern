// PERSONAGGI — elenco delle modifiche non salvate online, tenuto SUL DISPOSITIVO
// (F5.2, 22/12/2026): resta anche ricaricando la pagina, così nessuna si perde in
// silenzio. Si toglie una voce quando l'utente sceglie "Riprova" (e riesce) o
// "Lascia stare". All'uscita, se l'elenco non è vuoto, compare l'avviso.
// Ogni modifica aspetta il caricamento (stesso schema di review_store.dart).
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/save_issue.dart';

/// Chiave stabile sul dispositivo (non cambiarla).
const String saveIssueStoreKey = 'characters.saveIssues';

final saveIssuesProvider = NotifierProvider<SaveIssuesController, List<SaveIssue>>(SaveIssuesController.new);

class SaveIssuesController extends Notifier<List<SaveIssue>> {
  late Future<void> _ready;

  @override
  List<SaveIssue> build() {
    _ready = _load();
    return const [];
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(saveIssueStoreKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw);
      if (list is List) state = [for (final j in list) ?SaveIssue.fromJson(j)];
    } on FormatException {
      // Elenco rovinato: si riparte vuoti (non blocca l'app).
    }
  }

  /// Aspetta il caricamento (per l'avviso all'uscita).
  Future<List<SaveIssue>> loaded() async {
    await _ready;
    return state;
  }

  Future<void> add(SaveIssue issue) async {
    await _ready;
    final next = [...state, issue];
    state = next.length > maxSaveIssues ? next.sublist(next.length - maxSaveIssues) : next;
    await _save();
  }

  Future<void> remove(SaveIssue issue) async {
    await _ready;
    state = [for (final i in state) if (!identical(i, issue)) i];
    await _save();
  }

  Future<void> _save() async => (await SharedPreferences.getInstance())
      .setString(saveIssueStoreKey, jsonEncode([for (final i in state) i.toJson()]));
}
