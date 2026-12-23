// PERSONAGGI — aggiungere una DOTAZIONE all'inventario (24/12/2026).
// Una dotazione (OBJ029–035) non diventa una riga sua: arriva il suo contenitore (il primo
// del contenuto, es. lo zaino) come riga nuova e dentro tutti gli altri oggetti, ognuno
// con la sua quantità (10 torce, 2 olio…). Così il peso si conta una volta sola: quello
// degli oggetti veri, che per l'SRD inglese è proprio il peso della dotazione.
// Con [quantity] > 1 arrivano più contenitori, ognuno col suo contenuto.
// Errori (StateError) se manca un oggetto nel catalogo o l'inventario è pieno: in quel
// caso non si aggiunge niente (si restituisce il personaggio intero solo alla fine).
// Solo Dart puro.
import 'dart:math';

import '../../../compendium/domain/compendium_entry.dart';
import 'character.dart';
import 'inventory_actions.dart';
import 'item_stats.dart';

/// Oggetti di una dotazione: (codice, quantità), il contenitore per primo.
List<(String, int)> packContents(CompendiumEntry pack) => [
      for (final c in (pack.data['contents'] as List?) ?? const [])
        ('${(c as Map)['id']}', (c['count'] as num? ?? 1).toInt()),
    ];

Character addPackFromCatalog(
  Character c,
  CompendiumEntry pack,
  CatalogLookup lookup, {
  int quantity = 1,
  String? containerId,
  Random? random, // solo nei test
}) {
  final contents = packContents(pack);
  if (contents.isEmpty) throw StateError('${pack.id}: dotazione senza contenuto');
  if (quantity < 1) throw StateError('quantità non valida: $quantity');
  CompendiumEntry find(String id) => lookup(id) ?? (throw StateError('${pack.id}: $id non è nel catalogo'));
  final (boxId, _) = contents.first;
  final box = find(boxId);
  var out = c;
  for (var n = 0; n < quantity; n++) {
    final before = out.play.items.keys.toSet();
    out = addFromCatalog(out, box, quantity: 1, containerId: containerId, newRow: true, random: random);
    final rowId = out.play.items.keys.firstWhere((k) => !before.contains(k));
    for (final (id, count) in contents.skip(1)) {
      out = addFromCatalog(out, find(id), quantity: count, containerId: rowId, random: random);
    }
  }
  return out;
}
