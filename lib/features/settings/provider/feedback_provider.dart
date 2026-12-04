// Stato di Vibrazione e Suoni (feedback_settings.dart), salvato sul dispositivo
// (chiave feedback.v1) e letto in main.dart prima di aprire l'app.
// Prima volta (04/12/2026): la vibrazione riprende la vecchia scelta di Gameplay
// (gameplay.v1 → "vibration"), così chi l'aveva spenta la ritrova spenta.
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_settings_storage.dart';
import '../domain/feedback_settings.dart';
import 'gameplay_provider.dart';
import 'settings_provider.dart';

/// Chiave del salvataggio (non cambiarla: si perderebbero le scelte).
const String feedbackStorageKey = 'feedback.v1';

Map<String, dynamic>? _decode(String? raw) {
  if (raw == null) return null;
  try {
    final v = jsonDecode(raw);
    return v is Map<String, dynamic> ? v : null;
  } on FormatException {
    return null;
  }
}

Future<FeedbackSettings> loadSavedFeedback(LocalSettingsStorage storage) async {
  final saved = _decode(await storage.readString(feedbackStorageKey));
  final old = _decode(await storage.readString(gameplayStorageKey))?['vibration'];
  final result = FeedbackSettings.fromMap(saved, oldVibration: old is bool ? old : null);
  // Prima volta con una vecchia scelta: la si salva subito qui (Gameplay non la tiene più).
  if (saved == null && old is bool) {
    await storage.writeString(feedbackStorageKey, jsonEncode(result.toMap()));
  }
  return result;
}

final initialFeedbackProvider = Provider<FeedbackSettings>((ref) => const FeedbackSettings());

final feedbackProvider =
    NotifierProvider<FeedbackController, FeedbackSettings>(FeedbackController.new);

class FeedbackController extends Notifier<FeedbackSettings> {
  @override
  FeedbackSettings build() => ref.read(initialFeedbackProvider);

  Future<void> update(FeedbackSettings value) async {
    state = value;
    await ref
        .read(localSettingsStorageProvider)
        .writeString(feedbackStorageKey, jsonEncode(value.toMap()));
  }
}
