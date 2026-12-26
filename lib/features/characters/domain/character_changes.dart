// PERSONAGGI — solo i campi cambiati (F5.1, 22/12/2026).
// Quando si salva NON si riscrive tutto il personaggio, ma solo i campi cambiati, con il
// loro percorso ("play.items.<id>.quantity"). Serve per due dispositivi (es. telefono
// senza connessione e PC): cambi a campi diversi si sommano invece di cancellarsi.
// - Monete e quantità si salvano come DIFFERENZA (+10 mo, −1 freccia): se due
//   dispositivi usano una freccia a testa, alla fine ne mancano 2 (non 1).
// - Gli altri campi: vince l'ultimo che arriva al server (stesso campo cambiato su due
//   dispositivi).
// - Una riga tolta si cancella intera; una riga nuova si scrive intera.
// - Schema 1 → 2 (26/12/2026, punto 9): se il personaggio è ancora salvato in schema 1
//   ([Character.storedSchema]), la prima modifica scrive `schema: 2` e TUTTO `base` nella
//   stessa scrittura (mai "a metà"); `play` resta solo con i campi cambiati.
// In F5.2 il salvataggio traduce [FieldDelete] in FieldValue.delete() e [FieldIncrement]
// in FieldValue.increment(). Solo Dart puro.
import 'character.dart';
import 'character_codec.dart';

/// "Cancella questo campo".
class FieldDelete {
  const FieldDelete._();
}

const FieldDelete fieldDelete = FieldDelete._();

/// "Aggiungi [by] al numero che c'è sul server" (negativo = togli).
class FieldIncrement {
  const FieldIncrement(this.by);
  final int by;

  @override
  bool operator ==(Object other) => other is FieldIncrement && other.by == by;

  @override
  int get hashCode => by.hashCode;

  @override
  String toString() => 'FieldIncrement($by)';
}

/// Campi da scrivere per passare da [before] a [after]; vuoto se non è cambiato nulla.
Map<String, Object?> changedFields(Character before, Character after) {
  final out = <String, Object?>{};
  final b = encodeCharacter(before), a = encodeCharacter(after);
  if (before.storedSchema < characterSchema) {
    // Se il passaggio non va: è qui (schema e base insieme).
    _diff('play', b['play']! as Map<String, Object?>, a['play']! as Map<String, Object?>, out);
    if (out.isEmpty && sameValue(b['base'], a['base'])) return out;
    out['schema'] = characterSchema;
    out['base'] = a['base'];
    return out;
  }
  _diff('', b, a, out);
  return out;
}

void _diff(String prefix, Map<String, Object?> b, Map<String, Object?> a, Map<String, Object?> out) {
  for (final key in {...b.keys, ...a.keys}) {
    final path = prefix.isEmpty ? key : '$prefix.$key';
    final was = b[key];
    final now = a[key];
    if (prefix == 'play.purse') {
      // Monete: sempre come differenza, anche da/verso 0 (una moneta a 0 non si salva).
      final delta = (now is int ? now : 0) - (was is int ? was : 0);
      if (delta != 0) out[path] = FieldIncrement(delta);
    } else if (!a.containsKey(key)) {
      out[path] = fieldDelete;
    } else if (was is Map<String, Object?> && now is Map<String, Object?>) {
      _diff(path, was, now, out);
    } else if (!sameValue(was, now)) {
      out[path] = (_isCounter(path) && was is int && now is int) ? FieldIncrement(now - was) : now;
    }
  }
}

// Contatori salvati come differenza: le quantità delle righe (le monete sono sopra).
bool _isCounter(String path) => path.startsWith('play.items.') && path.endsWith('.quantity');

/// Stesso valore (anche mappe e liste, in qualsiasi ordine delle chiavi).
bool sameValue(Object? x, Object? y) {
  if (x is List && y is List) {
    if (x.length != y.length) return false;
    for (var i = 0; i < x.length; i++) {
      if (!sameValue(x[i], y[i])) return false;
    }
    return true;
  }
  if (x is Map && y is Map) {
    if (x.length != y.length) return false;
    return x.keys.every((k) => y.containsKey(k) && sameValue(x[k], y[k]));
  }
  return x == y;
}
