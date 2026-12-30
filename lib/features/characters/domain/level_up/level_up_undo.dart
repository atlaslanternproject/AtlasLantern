// SALI DI LIVELLO — annullare l'ULTIMA salita anche dopo essere tornati alla scheda (31/12/2026).
// Nel personaggio salvato non c'è scritto com'era prima (quali incantesimi o opzioni sono usciti con
// una sostituzione), quindi al momento della conferma il DISPOSITIVO tiene le due costruzioni, prima
// e dopo (last_level_store.dart): niente campi nuovi online e regole invariate.
// Si annulla solo se la classe è ancora com'era appena saliti: altrimenti null, mai a metà. Ciò che
// è stato aggiunto o tolto dopo (incantesimi, talenti) e tutto il resto non si tocca. Solo Dart puro.
import '../character.dart';
import '../character_build_codec.dart';
import '../character_changes.dart';
import '../character_validation.dart';

class LevelUndo {
  const LevelUndo(this.before, this.after);
  final CharacterBuild before;
  final CharacterBuild after;

  Map<String, Object?> toJson() => {'before': encodeBuild(before), 'after': encodeBuild(after)};

  /// null se i dati sul dispositivo sono rovinati.
  static LevelUndo? fromJson(Object? json) {
    if (json is! Map || json['before'] is! Map || json['after'] is! Map) return null;
    CharacterBuild read(String key) => decodeBuild({for (final e in (json[key]! as Map).entries) '${e.key}': e.value});
    final u = LevelUndo(read('before'), read('after'));
    return u.after.level == u.before.level + 1 ? u : null;
  }
}

/// [now] senza ciò che la salita ha aggiunto e con ciò che aveva tolto; [key] dice che cosa è uguale.
List<T> _back<T>(List<T> before, List<T> after, List<T> now, Object? Function(T x) key) {
  List<T> minus(List<T> from, List<T> less) {
    final gone = [for (final x in less) key(x)];
    bool leaves(T x) {
      final i = gone.indexWhere((g) => sameValue(g, key(x)));
      if (i >= 0) gone.removeAt(i); // uno solo per volta: un talento ripetibile può esserci due volte
      return i >= 0;
    }

    return [for (final x in from) if (!leaves(x)) x];
  }

  // Niente è cambiato dopo la salita: esattamente com'era, anche nell'ordine.
  if (sameValue([for (final x in now) key(x)], [for (final x in after) key(x)])) return before;
  final kept = minus(now, minus(after, before));
  return [...kept, ...minus(minus(before, after), kept)];
}

/// Il personaggio [now] senza l'ultima salita, o null se non si può fare in modo sicuro.
Character? withoutLastLevel(Character now, LevelUndo? u) {
  if (u == null) return null;
  final b = now.base.build;
  if (!sameValue(encodeBuild(b)['classes'], encodeBuild(u.after)['classes'])) return null;
  Object? feat(FeatPick f) => (encodeBuild(CharacterBuild(feats: [f]))['feats']! as List).single;
  List<String> list(List<String> Function(SpellPicks s) of) => _back(of(u.before.spells), of(u.after.spells), of(b.spells), (x) => x);
  final out = now.copyWith(
    base: now.base.copyWith(
      build: b.copyWith(
        classes: u.before.classes,
        feats: _back(u.before.feats, u.after.feats, b.feats, feat),
        spells: SpellPicks(cantrips: list((s) => s.cantrips), prepared: list((s) => s.prepared), book: list((s) => s.book)),
      ),
    ),
  );
  return validateCharacter(out).isEmpty ? out : null;
}
