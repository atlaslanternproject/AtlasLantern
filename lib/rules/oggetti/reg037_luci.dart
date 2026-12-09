// REG037 — Torce, lanterne e luci (cartella: oggetti).
// Regola: ogni luce ha la sua durata (dati SRD, es. Torcia 1 ora, Lampada 6 ore con un'ampolla
//   d'olio); si scala a mano (niente orologio reale) e c'è un promemoria quando si sta per
//   esaurire.
// Fonte: SRD 5.2.1 p. 95 (inglese).
// Esempio: torcia accesa (60 minuti), passano 55 minuti → promemoria; altri 10 → spenta.
// Test: test/rules/oggetti/reg037_luci_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg037Info = RuleInfo(code: 'REG037', folder: 'oggetti', file: 'reg037_luci', srdPage: 95);

/// Minuti prima della fine in cui compare il promemoria (se troppo presto: cambiare qui).
const int lightReminderMinutes = 10;

class LightTimer {
  const LightTimer({required this.durationMinutes, required this.remainingMinutes})
      : assert(remainingMinutes >= 0 && remainingMinutes <= durationMinutes);

  /// Luce appena accesa.
  const LightTimer.lit(this.durationMinutes) : remainingMinutes = durationMinutes;

  final int durationMinutes;
  final int remainingMinutes;

  bool get isOut => remainingMinutes == 0;

  /// Promemoria: si sta esaurendo.
  bool get needsReminder => !isOut && remainingMinutes <= lightReminderMinutes;

  /// Contatore manuale: passano [minutes] minuti (mai sotto 0).
  LightTimer advance(int minutes) {
    final left = remainingMinutes - minutes;
    return LightTimer(durationMinutes: durationMinutes, remainingMinutes: left < 0 ? 0 : left);
  }
}
