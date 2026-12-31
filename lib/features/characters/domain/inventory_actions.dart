// PERSONAGGI — aggiungere, spostare e togliere oggetti (F5.1, 22/12/2026).
// Ogni azione restituisce un personaggio NUOVO e lascia com'è quello di prima: così
// "Annulla" rimette semplicemente il personaggio precedente.
// - Aggiungere: se c'è già una riga uguale (stesso oggetto, stesso posto, nessuno stato
//   proprio) aumenta la quantità invece di creare un'altra riga (es. 20 frecce + 10).
// - Spostare: solo dentro un contenitore, mai dentro sé stesso o un suo contenuto.
// - Togliere un contenitore: il suo contenuto NON sparisce, va dove stava il contenitore.
// Errori (StateError) solo per richieste impossibili: l'interfaccia non deve proporle.
// Solo Dart puro.
import 'dart:math';

import '../../../compendium/domain/compendium_entry.dart';
import '../../../compendium/domain/entry_instance.dart';
import 'character.dart';
import 'character_limits.dart';
import 'inventory_item.dart';
import 'item_ids.dart';
import 'item_stats.dart';

/// Aggiunge [quantity] pezzi dell'oggetto [original] della Biblioteca; senza [quantity]
/// una confezione del manuale (20 frecce, 1 zaino). [newRow]: sempre una riga nuova, mai
/// sommata a una uguale (il contenitore di una dotazione, 24/12/2026).
Character addFromCatalog(
  Character c,
  CompendiumEntry original, {
  int? quantity,
  String? containerId,
  bool newRow = false,
  Random? random, // solo nei test
}) {
  final bundle = original.data['quantity'];
  quantity ??= bundle is num ? bundle.toInt() : 1;
  if (quantity < 1) throw StateError('quantità non valida: $quantity');
  final items = Map.of(c.play.items);
  final same = newRow ? null : items.entries.where((e) => _stackable(e.value, original.id, containerId)).firstOrNull;
  if (same != null) {
    final total = same.value.quantity + quantity;
    if (total > maxItemQuantity) throw StateError('troppi pezzi: $total');
    items[same.key] = same.value.copyWith(quantity: total);
    return c.withItems(items);
  }
  if (items.length >= maxInventoryItems) throw StateError('inventario pieno');
  if (quantity > maxItemQuantity) throw StateError('troppi pezzi: $quantity');
  var id = newItemId(random);
  while (items.containsKey(id)) {
    id = newItemId(random);
  }
  items[id] = InventoryItem(
    entry: EntryInstance(ref: original.id, refVersion: original.version),
    quantity: quantity,
    containerId: containerId,
  );
  return c.withItems(items);
}

// Riga a cui sommare: stesso oggetto e posto, niente cariche usate, luce, sintonia o modifiche.
bool _stackable(InventoryItem i, String ref, String? containerId) =>
    i.ref == ref &&
    i.containerId == containerId &&
    i.chargesLeft == null &&
    i.lightMinutesLeft == null &&
    !i.attuned &&
    i.worn != true &&
    i.entry.overrides.isEmpty;

/// Cambia la quantità di una riga; a 0 la riga si toglie.
Character setQuantity(Character c, String itemId, int quantity) {
  final item = _item(c, itemId);
  if (quantity < 0 || quantity > maxItemQuantity) throw StateError('quantità non valida: $quantity');
  if (quantity == 0) return removeItem(c, itemId);
  return c.withItems({...c.play.items, itemId: item.copyWith(quantity: quantity)});
}

/// Sposta una riga dentro il contenitore [containerId] (null = addosso).
Character moveItem(Character c, String itemId, String? containerId, CatalogLookup lookup) {
  final item = _item(c, itemId);
  if (containerId != null) {
    final target = _item(c, containerId);
    if (statsOf(target, lookup)?.isContainer != true) throw StateError('$containerId non è un contenitore');
    if (_isInside(c, containerId, itemId)) throw StateError('non può stare dentro sé stesso');
  }
  return c.withItems({...c.play.items, itemId: item.copyWith(containerId: containerId, worn: containerId != null && item.worn == true ? false : null)});
}

/// Toglie una riga; se era un contenitore, il contenuto passa dove stava lui.
Character removeItem(Character c, String itemId) {
  final removed = _item(c, itemId);
  final items = Map.of(c.play.items)..remove(itemId);
  for (final e in items.entries.toList()) {
    if (e.value.containerId == itemId) items[e.key] = e.value.copyWith(containerId: removed.containerId);
  }
  return c.withItems(items);
}

InventoryItem _item(Character c, String id) =>
    c.play.items[id] ?? (throw StateError('riga $id non trovata'));

// [candidate] è [ancestor] o sta (anche indirettamente) dentro di lui?
bool _isInside(Character c, String candidate, String ancestor) {
  String? cur = candidate;
  final seen = <String>{};
  while (cur != null && seen.add(cur)) {
    if (cur == ancestor) return true;
    cur = c.play.items[cur]?.containerId;
  }
  return false;
}
