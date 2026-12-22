// Vibrazioni di Atlas (04/12/2026): UNICO punto con gli schemi, uno riconoscibile
// per tipo (codici in feedback_settings.dart). Nessuna libreria: HapticFeedback di Flutter.
// - critico: due colpi forti;
// - fallimento critico: una vibrazione lunga;
// - danni subiti: tre colpi medi;
// - conferme e pulsanti: un tocco leggero.
// Dove c'è la vibrazione: telefono (app) e sito aperto da un telefono Android.
// Non c'è su computer, sull'app Windows e su iPhone dal sito (il browser non la permette).
// Se uno schema non si distingue bene: cambiare i passi qui sotto.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Pausa tra due colpi dello stesso schema.
const Duration _gap = Duration(milliseconds: 120);

/// true se questo dispositivo può vibrare (vedi intestazione).
bool get vibrationAvailable => kIsWeb
    ? defaultTargetPlatform == TargetPlatform.android
    : defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;

/// Passi dello schema del tipo [type].
List<Future<void> Function()> _pattern(String type) => switch (type) {
      'critical' => [HapticFeedback.heavyImpact, HapticFeedback.heavyImpact],
      'fumble' => [HapticFeedback.vibrate],
      'damage' => [
          HapticFeedback.mediumImpact,
          HapticFeedback.mediumImpact,
          HapticFeedback.mediumImpact,
        ],
      _ => [HapticFeedback.selectionClick],
    };

/// Esegue lo schema del tipo (chi chiama controlla prima le impostazioni).
Future<void> playHaptic(String type) async {
  final steps = _pattern(type);
  for (var i = 0; i < steps.length; i++) {
    if (i > 0) await Future<void>.delayed(_gap);
    await steps[i]();
  }
}
