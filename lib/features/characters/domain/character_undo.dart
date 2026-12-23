// PERSONAGGI — "Annulla" e applicazione dei campi cambiati (F5.2, 22/12/2026).
// "Annulla" toglie SOLO l'ultima azione (da [before] a [after]), non tutto il personaggio:
// - monete e quantità: la differenza al contrario (+1 freccia), così si sommano a quello
//   che è arrivato nel frattempo da un altro dispositivo;
// - gli altri campi tornano com'erano SOLO se nessuno li ha cambiati dopo: se un altro
//   dispositivo li ha già modificati, vince il suo cambiamento e il campo finisce in
//   [UndoPlan.skipped] (l'interfaccia lo dice: "una parte era già cambiata altrove").
// [applyFields] applica i campi a un documento come fa Firestore con update(): serve per
// mostrare subito il risultato sul dispositivo (e nei test). Solo Dart puro.
import 'character.dart';
import 'character_changes.dart';
import 'character_codec.dart';
import '../../../compendium/domain/entry_instance.dart' show readPath;

class UndoPlan {
  const UndoPlan(this.fields, this.skipped);

  /// Campi da scrivere per annullare.
  final Map<String, Object?> fields;

  /// Campi non annullati perché cambiati nel frattempo altrove.
  final List<String> skipped;
}

/// Annulla l'azione [before] → [after] sul personaggio com'è ORA ([current]).
UndoPlan undoPlan({required Character before, required Character after, required Character current}) {
  final now = encodeCharacter(current);
  final was = encodeCharacter(after);
  final fields = <String, Object?>{};
  final skipped = <String>[];
  changedFields(after, before).forEach((path, value) {
    if (value is FieldIncrement || sameValue(readPath(now, path), readPath(was, path))) {
      fields[path] = value;
    } else {
      skipped.add(path);
    }
  });
  return UndoPlan(fields, skipped);
}

/// Il personaggio [c] con i campi [fields] applicati.
Character applyToCharacter(Character c, Map<String, Object?> fields) =>
    decodeCharacter(c.id, applyFields(encodeCharacter(c), fields));

/// Applica [changes] a [doc] come Firestore update(): percorsi a punti, cancellazioni e
/// incrementi (un incremento su un campo che manca parte da 0).
Json applyFields(Json doc, Map<String, Object?> changes) {
  final out = _copy(doc) as Json;
  changes.forEach((path, value) {
    final keys = path.split('.');
    var node = out;
    for (final k in keys.take(keys.length - 1)) {
      final next = node[k];
      node = next is Json ? next : (node[k] = <String, Object?>{});
    }
    final last = keys.last;
    if (value is FieldDelete) {
      node.remove(last);
    } else if (value is FieldIncrement) {
      final cur = node[last];
      node[last] = (cur is int ? cur : 0) + value.by;
    } else {
      node[last] = _copy(value);
    }
  });
  return out;
}

Object? _copy(Object? v) => switch (v) {
      Map() => <String, Object?>{for (final e in v.entries) '${e.key}': _copy(e.value)},
      List() => [for (final x in v) _copy(x)],
      _ => v,
    };
