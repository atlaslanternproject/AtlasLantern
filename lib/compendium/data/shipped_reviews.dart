// COMPENDIO — revisioni già riportate nel pacchetto (F3, 09/12/2026).
// Il bug di prima: le approvazioni stavano SOLO sul dispositivo; se il browser perdeva i
// suoi dati (o si cambiava dispositivo) le voci tornavano "da rivedere". Ora lo script
// (tool/build_compendium.dart) copia tool/compendium/reviews.json in
// assets/compendium/reviews.json e la revisione PARTE DA LÌ: il dispositivo aggiunge solo
// le decisioni nuove, contate come "da riportare" finché lo script non le unisce.
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'review_store.dart';

/// Percorso nel pacchetto dell'app (generato dallo script, mai a mano).
const String shippedReviewsAsset = 'assets/compendium/reviews.json';

/// Revisioni dal testo di reviews.json (voci non valide saltate).
Map<String, EntryReview> parseReviews(String json) {
  final m = (jsonDecode(json) as Map)['reviews'] as Map? ?? const {};
  return {for (final MapEntry(:key, :value) in m.entries) key as String: ?EntryReview.fromJson(value)};
}

/// Revisioni riportate nel pacchetto; vuoto se il file manca o è rovinato (nessun blocco).
final shippedReviewsProvider = FutureProvider<Map<String, EntryReview>>((ref) async {
  try {
    return parseReviews(await rootBundle.loadString(shippedReviewsAsset));
  } catch (_) {
    return const {};
  }
});
