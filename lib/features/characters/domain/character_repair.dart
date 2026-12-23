// PERSONAGGI — pulizia degli avanzi (F5.2, 22/12/2026).
// Con due dispositivi senza connessione possono restare sul server dati "strani", che
// l'app non mostra (character_codec.dart) e qui sistema con una scrittura:
// - monete sotto zero (le stesse monete spese su due dispositivi) → riportate a 0 con un
//   incremento, così non si perde nulla di quello che arriva nel frattempo;
// - righe senza oggetto o con 0 pezzi o meno (lo stesso pezzo usato due volte, o una riga
//   tolta su un dispositivo e usata sull'altro) → tolte;
// - righe dentro un contenitore che non c'è più → tornano "addosso".
// Righe con un identificativo non nostro: non si toccano (non hanno un percorso sicuro).
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'character_changes.dart';
import 'character_codec.dart';
import 'item_ids.dart';

/// Campi da scrivere per pulire il documento [raw] così com'è sul server; vuoto se è pulito.
Map<String, Object?> repairFields(Json raw) {
  final out = <String, Object?>{};
  final play = raw['play'] is Map ? raw['play']! as Map : const {};
  final purse = play['purse'] is Map ? play['purse']! as Map : const {};
  for (final e in purse.entries) {
    final v = e.value;
    if (Coin.byCode('${e.key}') != null && v is int && v < 0) out['play.purse.${e.key}'] = FieldIncrement(-v);
  }
  final items = play['items'] is Map ? play['items']! as Map : const {};
  final kept = <String>{};
  for (final e in items.entries) {
    final id = '${e.key}';
    if (!isValidItemId(id)) continue;
    final row = e.value is Map ? {for (final x in (e.value as Map).entries) '${x.key}': x.value} : null;
    if (row == null || decodeItem(row) == null) {
      out['play.items.$id'] = fieldDelete;
    } else {
      kept.add(id);
    }
  }
  for (final id in kept) {
    final box = (items[id] as Map)['containerId'];
    if (box != null && (box == id || !kept.contains(box))) out['play.items.$id.containerId'] = fieldDelete;
  }
  return out;
}
