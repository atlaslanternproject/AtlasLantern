// PERSONAGGI — stato di gioco: che cosa è successo al tavolo (31/12/2026,
// docs/decisioni/PROPOSTA-UNICA-STATO-E-CLASSI.md). Si salva ciò che è SPESO, non ciò che resta: se si
// sale di livello o il DM corregge un numero, il conto resta giusto.
// - I numeri restano GREZZI, come sul server: danni o slot possono stare sotto zero (due dispositivi
//   senza rete che curano insieme) o sopra il massimo. Li sistema chi li mostra (sheet_state.dart):
//   correggerli qui falserebbe la differenza da salvare (character_changes.dart).
// - Slot per chiave: '1'…'9' = livello, [pactSlots] = Magia del patto. Dadi Vita per codice di classe.
// - Tutti i campi sono facoltativi nel documento: manca = 0, no o niente. Stessi limiti di
//   firestore.rules (validState) e character_limits.dart. Solo Dart puro.
import 'character_limits.dart';

/// Chiave degli slot della Magia del patto.
const String pactSlots = 'pact';

class GameState {
  const GameState({
    this.damage = 0,
    this.temp = 0,
    this.slots = const {},
    this.hitDice = const {},
    this.uses = const {},
    this.inspiration = false,
    this.conditions = const {},
    this.exhaustion = 0,
    this.concentration = '',
    this.deathOk = 0,
    this.deathFail = 0,
  });

  /// Punti ferita persi.
  final int damage;

  /// Punti ferita temporanei.
  final int temp;

  /// Slot spesi, Dadi Vita spesi (per classe), usi spesi (per codice).
  final Map<String, int> slots;
  final Map<String, int> hitDice;
  final Map<String, int> uses;

  /// Ispirazione eroica.
  final bool inspiration;

  /// Condizioni attive: codice (CND…) → durata scritta a mano ('' = non detta).
  final Map<String, String> conditions;

  /// Livelli di Indebolimento (0–6).
  final int exhaustion;

  /// Codice dell'incantesimo su cui è concentrato ('' = nessuno).
  final String concentration;

  /// Tiri contro la morte: successi e fallimenti (0–3).
  final int deathOk;
  final int deathFail;

  GameState copyWith({
    int? damage,
    int? temp,
    Map<String, int>? slots,
    Map<String, int>? hitDice,
    Map<String, int>? uses,
    bool? inspiration,
    Map<String, String>? conditions,
    int? exhaustion,
    String? concentration,
    int? deathOk,
    int? deathFail,
  }) =>
      GameState(
        damage: damage ?? this.damage,
        temp: temp ?? this.temp,
        slots: slots ?? this.slots,
        hitDice: hitDice ?? this.hitDice,
        uses: uses ?? this.uses,
        inspiration: inspiration ?? this.inspiration,
        conditions: conditions ?? this.conditions,
        exhaustion: exhaustion ?? this.exhaustion,
        concentration: concentration ?? this.concentration,
        deathOk: deathOk ?? this.deathOk,
        deathFail: deathFail ?? this.deathFail,
      );
}

/// Solo i campi diversi dal valore normale; null = personaggio riposato.
Map<String, Object?>? encodeState(GameState s) {
  Map<String, Object?>? counts(Map<String, int> m) {
    final out = <String, Object?>{for (final e in m.entries) if (e.value != 0) e.key: e.value};
    return out.isEmpty ? null : out;
  }

  final out = <String, Object?>{
    if (s.damage != 0) 'damage': s.damage,
    if (s.temp != 0) 'temp': s.temp,
    'slots': ?counts(s.slots),
    'hitDice': ?counts(s.hitDice),
    'uses': ?counts(s.uses),
    if (s.inspiration) 'inspiration': true,
    if (s.conditions.isNotEmpty)
      'conditions': <String, Object?>{for (final e in s.conditions.entries) e.key: <String, Object?>{'duration': e.value}},
    if (s.exhaustion != 0) 'exhaustion': s.exhaustion,
    if (s.concentration.isNotEmpty) 'concentration': s.concentration,
    if (s.deathOk != 0) 'deathOk': s.deathOk,
    if (s.deathFail != 0) 'deathFail': s.deathFail,
  };
  return out.isEmpty ? null : out;
}

/// Lettura tollerante: un campo rovinato vale come se mancasse.
GameState decodeState(Object? json) {
  if (json is! Map) return const GameState();
  int number(Object? v) => v is num && v.isFinite ? v.toInt() : 0;
  Map<String, int> counts(Object? v) => {
        if (v is Map)
          for (final e in v.entries)
            if (number(e.value) != 0) '${e.key}': number(e.value),
      };
  final conditions = json['conditions'];
  final spell = json['concentration'];
  return GameState(
    damage: number(json['damage']),
    temp: number(json['temp']).clamp(0, maxStatePoints),
    slots: counts(json['slots']),
    hitDice: counts(json['hitDice']),
    uses: counts(json['uses']),
    inspiration: json['inspiration'] == true,
    conditions: {
      if (conditions is Map)
        for (final e in conditions.entries) '${e.key}': e.value is Map && (e.value as Map)['duration'] is String ? (e.value as Map)['duration'] as String : '',
    },
    exhaustion: number(json['exhaustion']).clamp(0, maxExhaustion),
    concentration: spell is String && spell.length <= maxCodeLength ? spell : '',
    deathOk: number(json['deathOk']).clamp(0, 3),
    deathFail: number(json['deathFail']).clamp(0, 3),
  );
}

/// Problema dello stato di gioco (tradotto a schermo come gli altri di character_validation.dart).
const String problemState = 'state';

/// Stessi controlli di validState, più ciò che le regole non sanno guardare (codici e numeri).
List<String> stateProblems(GameState s) {
  bool points(int v, int low) => v >= low && v <= maxStatePoints;
  bool codes(Iterable<String> keys) => keys.every((k) => _key.hasMatch(k));
  final ok = points(s.damage, -maxStatePoints) &&
      points(s.temp, 0) &&
      s.slots.length <= maxSlotKinds &&
      s.slots.keys.every(_slotKey.hasMatch) &&
      s.hitDice.length <= maxHitDiceKinds &&
      s.uses.length <= maxUseKinds &&
      s.conditions.length <= maxConditions &&
      codes([...s.hitDice.keys, ...s.uses.keys, ...s.conditions.keys]) &&
      [...s.slots.values, ...s.hitDice.values, ...s.uses.values].every((v) => points(v, -maxStatePoints)) &&
      s.conditions.values.every((d) => d.length <= maxDurationLength) &&
      s.exhaustion >= 0 && s.exhaustion <= maxExhaustion &&
      s.concentration.length <= maxCodeLength &&
      s.deathOk >= 0 && s.deathOk <= 3 && s.deathFail >= 0 && s.deathFail <= 3;
  return ok ? const [] : const [problemState];
}

// Le chiavi finiscono nel percorso del campo ("play.state.uses.rage"): niente punti né simboli.
final RegExp _key = RegExp(r'^[A-Za-z][A-Za-z0-9_]{0,39}$');
final RegExp _slotKey = RegExp('^([1-9]|$pactSlots)\$');
