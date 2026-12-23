// PERSONAGGI — aggiungere una DOTAZIONE all'inventario (24/12/2026).
// Una dotazione (OBJ029–035) non diventa una riga sua: arriva il suo contenitore (il primo
// del contenuto, es. lo zaino) come riga nuova e dentro tutti gli altri oggetti, ognuno
// con la sua quantità (10 torce, 2 olio…). Così il peso si conta una volta sola: quello
// degli oggetti veri, che per l'SRD inglese è proprio il peso della dotazione.
// Con [quantity] > 1 arrivano più contenitori, ognuno col suo contenuto.
// Capacità (DA-CONFERMARE 43, scelta del 23/12/2026): il contenitore non supera la sua
// capacità. Se il contenuto è troppo, la riga più pesante va ADDOSSO al personaggio, e si
// ripete finché il resto ci sta (a pari peso esce la prima nell'ordine dell'SRD). Il peso
// totale non cambia e gli oggetti si spostano come sempre. Vale solo quando si aggiunge:
// gli inventari già salvati non si toccano.
// Errori (StateError) se manca un oggetto nel catalogo o l'inventario è pieno: in quel
// caso non si aggiunge niente (si restituisce il personaggio intero solo alla fine).
// Solo Dart puro.
import 'dart:math';

import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/domain/entry_instance.dart';
import 'character.dart';
import 'inventory_actions.dart';
import 'inventory_item.dart';
import 'item_stats.dart';

/// Oggetti di una dotazione: (codice, quantità), il contenitore per primo.
List<(String, int)> packContents(CompendiumEntry pack) => [
      for (final c in (pack.data['contents'] as List?) ?? const [])
        ('${(c as Map)['id']}', (c['count'] as num? ?? 1).toInt()),
    ];

/// Come si divide il contenuto: [inside] nel contenitore, [outside] addosso.
typedef PackSplit = ({String box, List<(String, int)> inside, List<(String, int)> outside});

/// Divide il contenuto di [pack] secondo la capacità del suo contenitore.
PackSplit splitPack(CompendiumEntry pack, CatalogLookup lookup) {
  final contents = packContents(pack);
  if (contents.isEmpty) throw StateError('${pack.id}: dotazione senza contenuto');
  final (box, _) = contents.first;
  final inside = contents.skip(1).toList();
  final outside = <(String, int)>[];
  double weight((String, int) r) {
    final s = statsOf(InventoryItem(entry: EntryInstance(ref: r.$1, refVersion: 1), quantity: r.$2), lookup);
    if (s == null) throw StateError('${pack.id}: ${r.$1} non è nel catalogo');
    return s.weightLb * r.$2;
  }

  final cap = statsOf(InventoryItem(entry: EntryInstance(ref: box, refVersion: 1), quantity: 1), lookup)?.capacityLb;
  var load = inside.fold<double>(0, (a, r) => a + weight(r));
  while (cap != null && load > cap && inside.isNotEmpty) {
    var heaviest = inside.first;
    for (final r in inside) {
      if (weight(r) > weight(heaviest)) heaviest = r;
    }
    inside.remove(heaviest);
    outside.add(heaviest);
    load -= weight(heaviest);
  }
  return (box: box, inside: inside, outside: outside);
}

Character addPackFromCatalog(
  Character c,
  CompendiumEntry pack,
  CatalogLookup lookup, {
  int quantity = 1,
  String? containerId,
  Random? random, // solo nei test
}) {
  if (quantity < 1) throw StateError('quantità non valida: $quantity');
  final split = splitPack(pack, lookup);
  CompendiumEntry find(String id) => lookup(id) ?? (throw StateError('${pack.id}: $id non è nel catalogo'));
  final box = find(split.box);
  var out = c;
  for (var n = 0; n < quantity; n++) {
    final before = out.play.items.keys.toSet();
    out = addFromCatalog(out, box, quantity: 1, containerId: containerId, newRow: true, random: random);
    final rowId = out.play.items.keys.firstWhere((k) => !before.contains(k));
    for (final (id, count) in split.inside) {
      out = addFromCatalog(out, find(id), quantity: count, containerId: rowId, random: random);
    }
    // Quello che non ci sta: addosso al personaggio (containerId null), anche se il
    // contenitore è stato messo dentro un altro (es. un barile).
    for (final (id, count) in split.outside) {
      out = addFromCatalog(out, find(id), quantity: count, random: random);
    }
  }
  return out;
}
