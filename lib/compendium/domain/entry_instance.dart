// COMPENDIO — istanze (Questionario 9, 08/12/2026): riferimento all'originale +
// campi cambiati a mano (dal giocatore o dal DM). L'originale non cambia mai.
// Quando il catalogo si aggiorna:
// - le correzioni arrivano da sole sui campi NON cambiati a mano;
// - se toccano un campo cambiato a mano NON si sovrascrive in silenzio: il campo
//   finisce tra i conflitti e l'app chiede quale tenere.
// Percorsi dei campi con il punto: 'data.range.feet', 'name.it'. Solo Dart puro.
import 'compendium_entry.dart';

class EntryInstance {
  const EntryInstance({
    required this.ref,
    required this.refVersion,
    this.overrides = const {},
    this.baseValues = const {},
    this.note,
  });

  /// ID della voce originale.
  final String ref;

  /// Versione del catalogo vista l'ultima volta.
  final int refVersion;

  /// Campi cambiati a mano: {'data.range.feet': 120}.
  final Map<String, Object?> overrides;

  /// Valore dell'originale quando il campo è stato cambiato (serve a capire se
  /// il catalogo l'ha corretto nel frattempo).
  final Map<String, Object?> baseValues;
  final String? note;

  /// Valore di un campo: quello cambiato a mano, altrimenti quello del catalogo.
  Object? valueOf(CompendiumEntry original, String path) =>
      overrides.containsKey(path) ? overrides[path] : readPath(original.toJson(), path);

  /// Campi cambiati a mano che l'aggiornamento [updated] ha toccato anche lui.
  List<String> conflictsWith(CompendiumEntry updated) {
    if (updated.version <= refVersion) return const [];
    final json = updated.toJson();
    return [
      for (final path in overrides.keys)
        if (baseValues.containsKey(path) && readPath(json, path) != baseValues[path]) path,
    ];
  }

  /// Dopo la scelta del giocatore/DM: [keepMine] = campi da tenere com'erano.
  EntryInstance acceptUpdate(CompendiumEntry updated, {Set<String> keepMine = const {}}) {
    final json = updated.toJson();
    final conflicts = conflictsWith(updated).toSet();
    final kept = <String, Object?>{};
    final base = <String, Object?>{};
    for (final path in overrides.keys) {
      if (!conflicts.contains(path) || keepMine.contains(path)) {
        kept[path] = overrides[path];
        base[path] = readPath(json, path);
      }
    }
    return EntryInstance(ref: ref, refVersion: updated.version, overrides: kept, baseValues: base, note: note);
  }
}

/// Legge un campo con il percorso a punti ('data.range.feet'); null se manca.
Object? readPath(Map<String, Object?> json, String path) {
  Object? cur = json;
  for (final key in path.split('.')) {
    if (cur is! Map) return null;
    cur = cur[key];
  }
  return cur;
}
