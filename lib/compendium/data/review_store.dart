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
/// Chiave sul dispositivo (resta anche dopo la pulizia all'uscita: core/storage/device_wipe.dart).
const String reviewStoreKey = 'compendium.reviews';

class ReviewsController extends Notifier<Map<String, EntryReview>> {
  /// Caricamento dal dispositivo: OGNI modifica lo aspetta (08/12/2026). Prima una
  /// revisione fatta subito dopo l'apertura veniva salvata da sola (cancellando le
  /// altre) e poi sovrascritta dal caricamento: l'approvata "spariva".
  late Future<void> _ready;

  @override
  Map<String, EntryReview> build() {
    _ready = _load();
    return const {};
  }

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(reviewStoreKey);
    if (raw == null) return;
    try {
      final m = jsonDecode(raw) as Map;
      // Le modifiche fatte nel frattempo (se ce ne sono) vincono su quelle salvate.
      state = {
        for (final MapEntry(:key, :value) in m.entries) key as String: ?EntryReview.fromJson(value),
        ...state,
      };
    } catch (_) {
      // dati rovinati: si riparte da zero senza bloccare la pagina
    }
  }

  Future<void> set(String id, String status, {String? note, DateTime? now}) async {
    await _ready;
    await _save({...state, id: EntryReview(status: status, note: note, at: now ?? DateTime.now())});
  }

  /// Stesso stato a più voci insieme (Approva tutti i filtrati). Restituisce lo stato
  /// di prima di ogni voce (null = nessuna revisione) per poter annullare.
  Future<Map<String, EntryReview?>> setMany(Iterable<String> ids, String status, {DateTime? now}) async {
    await _ready;
    final before = {for (final id in ids) id: state[id]};
    final at = now ?? DateTime.now();
    await _save({...state, for (final id in ids) id: EntryReview(status: status, at: at)});
    return before;
  }

  /// Rimette le voci com'erano (annulla l'ultima approvazione multipla).
  Future<void> restore(Map<String, EntryReview?> before) async {
    await _ready;
    final next = {...state};
    before.forEach((id, r) => r == null ? next.remove(id) : next[id] = r);
    await _save(next);
  }

  Future<void> remove(String id) async {
    await _ready;
    await _save({...state}..remove(id));
  }

  Future<void> _save(Map<String, EntryReview> next) async {
    state = next;
    await (await SharedPreferences.getInstance())
        .setString(reviewStoreKey, jsonEncode({for (final e in next.entries) e.key: e.value.toJson()}));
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
