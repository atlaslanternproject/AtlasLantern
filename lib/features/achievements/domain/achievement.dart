// Q11-6 (09/12/2026) — TRAGUARDI leggeri (modello Traguardi.dc.html): solo per ricordo,
// niente premi né scadenze. Elenco fisso, testi nei file di traduzione.
// Attivi ora: primo 20 naturale, Topo di biblioteca (50 voci del compendio aperte),
// guida di Lucien completata. "In arrivo" (servono personaggi e sessioni):
// prima sessione, un eroe è nato, per un soffio, veterano del tavolo.
// Il codice [key] si salva sul dispositivo: non cambiarlo.
// Per attivare un traguardo "in arrivo": available = true e il suo aggancio nel codice.

enum Achievement {
  firstNat20('first_nat20', goal: 1),
  bookworm('bookworm', goal: 50),
  guideDone('guide_done', goal: 1),
  firstSession('first_session', goal: 1, available: false),
  heroBorn('hero_born', goal: 1, available: false),
  closeCall('close_call', goal: 1, available: false),
  veteran('veteran', goal: 10, available: false);

  const Achievement(this.key, {required this.goal, this.available = true});

  /// Codice stabile salvato sul dispositivo.
  final String key;

  /// Quante volte serve (es. 50 voci aperte); 1 = basta una volta.
  final int goal;

  /// false = "in arrivo": si vede nell'elenco ma non si può ancora ottenere.
  final bool available;

  static Achievement? fromKey(String key) =>
      Achievement.values.where((a) => a.key == key).firstOrNull;
}

/// Traguardi ottenuti e interruttore (Impostazioni > Gameplay), salvati sul dispositivo.
class AchievementState {
  const AchievementState({this.enabled = true, this.unlocked = const {}});

  /// false = niente avvisi di Lucien (i traguardi si segnano comunque, per non perderli).
  final bool enabled;

  /// Traguardo → quando è stato ottenuto.
  final Map<Achievement, DateTime> unlocked;

  bool has(Achievement a) => unlocked.containsKey(a);

  AchievementState copyWith({bool? enabled, Map<Achievement, DateTime>? unlocked}) =>
      AchievementState(enabled: enabled ?? this.enabled, unlocked: unlocked ?? this.unlocked);

  Map<String, Object> toMap() => {
        'enabled': enabled,
        'unlocked': {for (final e in unlocked.entries) e.key.key: e.value.millisecondsSinceEpoch},
      };

  /// Valori non validi: si scartano senza errori.
  factory AchievementState.fromMap(Object? raw) {
    if (raw is! Map) return const AchievementState();
    final u = raw['unlocked'];
    return AchievementState(
      enabled: raw['enabled'] != false,
      unlocked: {
        if (u is Map)
          for (final e in u.entries)
            if (Achievement.fromKey('${e.key}') case final a? when e.value is int)
              a: DateTime.fromMillisecondsSinceEpoch(e.value as int),
      },
    );
  }
}
