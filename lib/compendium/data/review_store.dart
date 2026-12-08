// COMPENDIO — revisioni del proprietario (Revisione compendio, modalità sviluppatore,
// 08/12/2026). Come funziona (scelta semplice, niente regole Firestore nuove):
// 1. Approva / Da correggere (con nota) si salvano SUL DISPOSITIVO;
// 2. "Copia le revisioni" mette negli appunti il JSON nel formato di
//    tool/compendium/reviews.json;
// 3. si incolla a Claude (o si salva in un file) e lo script le unisce:
//    `dart run tool/build_compendium.dart --reviews-in <file>` → pacchetti
//    rigenerati → con la pubblicazione del sito le voci approvate diventano visibili.
// Una revisione già arrivata nel pacchetto si può togliere dal dispositivo.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stati di revisione (codici stabili, uguali a reviews.json).
const String reviewApproved = 'approvata';
const String reviewToFix = 'da_correggere';

class EntryReview {
  const EntryReview({required this.status, this.note, required this.at});

  final String status;
  final String? note;
  final DateTime at;

  Map<String, Object> toJson() => {
        'status': status,
        if (note != null && note!.isNotEmpty) 'note': note!,
        'at': at.toIso8601String().substring(0, 10),
      };

  static EntryReview? fromJson(Object? j) {
    if (j is! Map || (j['status'] != reviewApproved && j['status'] != reviewToFix)) return null;
    return EntryReview(
      status: j['status'] as String,
      note: j['note'] as String?,
      at: DateTime.tryParse('${j['at']}') ?? DateTime(2026),
    );
  }
}

/// Chiave stabile sul dispositivo (non cambiarla).
const String _key = 'compendium.reviews';

class ReviewsController extends Notifier<Map<String, EntryReview>> {
  @override
  Map<String, EntryReview> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    try {
      final m = jsonDecode(raw) as Map;
      state = {
        for (final MapEntry(:key, :value) in m.entries) key as String: ?EntryReview.fromJson(value),
      };
    } catch (_) {
      // dati rovinati: si riparte da zero senza bloccare la pagina
    }
  }

  Future<void> set(String id, String status, {String? note, DateTime? now}) =>
      _save({...state, id: EntryReview(status: status, note: note, at: now ?? DateTime.now())});

  Future<void> remove(String id) => _save({...state}..remove(id));

  Future<void> _save(Map<String, EntryReview> next) async {
    state = next;
    await (await SharedPreferences.getInstance())
        .setString(_key, jsonEncode({for (final e in next.entries) e.key: e.value.toJson()}));
  }

  /// Testo da incollare (formato di tool/compendium/reviews.json), ID in ordine.
  String exportJson() {
    final ids = state.keys.toList()..sort();
    return const JsonEncoder.withIndent(' ')
        .convert({'reviews': {for (final id in ids) id: state[id]!.toJson()}});
  }
}

final compendiumReviewsProvider =
    NotifierProvider<ReviewsController, Map<String, EntryReview>>(ReviewsController.new);
