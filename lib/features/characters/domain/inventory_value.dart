// PERSONAGGI — quanto valgono gli oggetti dell'inventario (30/12/2026, disegno "inventario"):
// prezzo del manuale (data.priceCp, in monete di rame) per il numero di pezzi. Gli oggetti venduti a
// confezioni (20 frecce) dividono il prezzo come il peso (item_stats.dart). Oggetti personali e voci
// non più nel catalogo non hanno prezzo: contano 0. È un'informazione, non un prezzo di vendita.
// Solo Dart puro.
import 'character.dart';
import 'item_stats.dart';

/// Valore degli oggetti in monete di rame, arrotondato alla moneta intera.
int itemsValueCp(Character c, CatalogLookup lookup) {
  var total = 0.0;
  for (final i in c.play.items.values) {
    final original = i.personal == null ? lookup(i.ref) : null;
    if (original == null) continue;
    final price = i.entry.valueOf(original, 'data.priceCp');
    if (price is num) total += price / (statsOf(i, lookup)?.bundle ?? 1) * i.quantity;
  }
  return total.round();
}
