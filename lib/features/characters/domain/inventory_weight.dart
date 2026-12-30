// PERSONAGGI — peso, carico e avvisi dell'inventario (F5.1, 22/12/2026).
// Collega i dati del personaggio alle regole: REG030 (peso delle monete, solo se
// l'interruttore è acceso), REG031 (carico per Forza e taglia), REG032 (contenitori).
// Solo AVVISI, mai blocchi: il DM ha l'ultima parola. Il contenuto di un contenitore
// comprende anche quello dei contenitori dentro (una borsa nello zaino). Sintonia
// (REG035): solo dato, nessun avviso per ora (decisione del 22/12/2026).
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';
import 'character_scores.dart';
import 'inventory_item.dart';
import 'item_stats.dart';

/// Codice dell'avviso per un oggetto non più nel catalogo (tradotto a schermo).
const String missingEntryNotice = 'missing_entry';

/// Peso di una riga (pezzi × peso di un pezzo); 0 se l'oggetto manca dal catalogo.
double rowWeightLb(InventoryItem item, CatalogLookup lookup) =>
    (statsOf(item, lookup)?.weightLb ?? 0) * item.quantity;

/// Peso del contenuto del contenitore [containerId], anche dentro altri contenitori.
double contentsWeightLb(Character c, String containerId, CatalogLookup lookup) {
  var total = 0.0;
  final seen = <String>{containerId};
  final queue = [containerId];
  while (queue.isNotEmpty) {
    final parent = queue.removeLast();
    for (final e in c.play.items.entries) {
      if (e.value.containerId != parent || !seen.add(e.key)) continue; // `seen`: niente giri infiniti
      total += rowWeightLb(e.value, lookup);
      queue.add(e.key);
    }
  }
  return total;
}

/// Peso totale portato: tutte le righe + monete se l'interruttore è acceso.
double totalLoadLb(Character c, CatalogLookup lookup) {
  final items = c.play.items.values.fold<double>(0, (a, i) => a + rowWeightLb(i, lookup));
  return items + coinLoadLb(c.play.purse, dmCountsCoins: c.play.countCoinWeight);
}

/// Avvisi dell'inventario: carico superato, contenitori troppo pieni, voci mancanti.
List<RuleNotice> inventoryNotices(Character c, CatalogLookup lookup) {
  final notices = <RuleNotice>[];
  final load = checkLoad(totalLoadLb(c, lookup), strength: finalStrength(c.base), size: c.base.size);
  if (load != null) notices.add(load);
  for (final e in c.play.items.entries) {
    final stats = statsOf(e.value, lookup);
    if (stats == null) {
      notices.add(RuleNotice('$missingEntryNotice:${e.key}', NoticeKind.suggestion, sheet: e.value.ref));
      continue;
    }
    final cap = stats.capacityLb;
    if (cap == null) continue;
    final full = checkContainer(e.key, capacityLb: cap, contentsLb: contentsWeightLb(c, e.key, lookup));
    if (full != null) notices.add(full);
  }
  return notices;
}
