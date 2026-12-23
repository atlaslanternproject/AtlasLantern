// PERSONAGGI — l'inventario come albero (F5.5, 22/12/2026): cosa sta addosso, cosa sta
// dentro ogni contenitore (anche contenitori dentro contenitori) e dove si può spostare
// una riga (mai dentro sé stessa o dentro un suo contenuto: come moveItem). Righe in
// ordine di nome, così l'elenco non salta quando cambia una quantità. Solo Dart puro.
import 'character.dart';
import 'character_listing.dart';
import 'inventory_item.dart';
import 'item_stats.dart';

/// Una riga dell'elenco a schermo: identificativo, riga e profondità (0 = addosso).
typedef InventoryRow = ({String id, InventoryItem item, int depth});

/// Tutte le righe in ordine: ogni contenitore seguito dal suo contenuto, rientrato.
/// [name] dà il nome a schermo di una riga (per l'ordine).
List<InventoryRow> inventoryRows(Character c, String Function(InventoryItem) name) {
  final items = c.play.items;
  // Una riga con un contenitore che non esiste più sta addosso (character_repair lo pulirà).
  String? parentOf(InventoryItem i) => items.containsKey(i.containerId) ? i.containerId : null;
  final out = <InventoryRow>[];
  final seen = <String>{};
  void add(String? parent, int depth) {
    final kids = items.entries.where((e) => parentOf(e.value) == parent).toList()
      ..sort((a, b) => sortKey(name(a.value)).compareTo(sortKey(name(b.value))));
    for (final e in kids) {
      if (!seen.add(e.key)) continue; // niente giri infiniti con dati rovinati
      out.add((id: e.key, item: e.value, depth: depth));
      add(e.key, depth + 1);
    }
  }

  add(null, 0);
  // Righe rimaste fuori (contenitori che si contengono a vicenda): in fondo, addosso.
  for (final e in items.entries) {
    if (seen.add(e.key)) out.add((id: e.key, item: e.value, depth: 0));
  }
  return out;
}

/// Contenitori in cui la riga [itemId] si può spostare (null = nuova riga, tutti).
List<String> moveTargets(Character c, String? itemId, CatalogLookup lookup) => [
      for (final e in c.play.items.entries)
        if (statsOf(e.value, lookup)?.isContainer == true && !_inside(c, e.key, itemId)) e.key,
    ];

// [candidate] è [ancestor] o sta (anche indirettamente) dentro di lui?
bool _inside(Character c, String candidate, String? ancestor) {
  if (ancestor == null) return false;
  String? cur = candidate;
  final seen = <String>{};
  while (cur != null && seen.add(cur)) {
    if (cur == ancestor) return true;
    cur = c.play.items[cur]?.containerId;
  }
  return false;
}
