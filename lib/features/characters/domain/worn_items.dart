// PERSONAGGI — che cosa è indossato o impugnato (31/12/2026, disegno "inventario"): un segno nella riga
// dell'inventario (InventoryItem.worn). Un'armatura e uno scudo alla volta: segnandone uno, l'altro
// si toglie. Le armi non hanno limiti: decide il tavolo.
// - Mai detto niente (tutti i segni null): la CA si calcola come prima, con ciò che si ha addosso.
// - Detto almeno una volta per le armature (o per gli scudi): contano solo quelle segnate, anche
//   nessuna. Così chi si toglie l'armatura vede davvero la CA senza.
// - Ciò che sta in un contenitore non è indossato: indossarlo lo porta addosso.
// Regole: REG046, REG049. Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import 'character.dart';
import 'inventory_item.dart';
import 'item_stats.dart';

enum WearKind { armor, shield, weapon }

/// Si può indossare o impugnare? null = no.
WearKind? wearKind(InventoryItem i, CatalogLookup lookup) {
  final data = i.personal != null ? null : lookup(i.ref)?.data;
  return switch (data?['category']) {
    'armor' => data!['armorCategory'] == 'shield' ? WearKind.shield : WearKind.armor,
    'weapon' => WearKind.weapon,
    _ => null,
  };
}

bool isWorn(InventoryItem i) => i.worn == true && i.containerId == null;

/// Indossa o toglie la riga [id].
Character wearItem(Character c, String id, {required bool on, required CatalogLookup lookup}) {
  final item = c.play.items[id] ?? (throw StateError('riga $id non trovata'));
  final kind = wearKind(item, lookup) ?? (throw StateError('$id non si indossa'));
  return c.withItems({
    for (final MapEntry(:key, :value) in c.play.items.entries)
      key: key == id
          ? (on ? value.copyWith(worn: true, containerId: null) : value.copyWith(worn: false))
          : on && kind != WearKind.weapon && value.worn == true && wearKind(value, lookup) == kind
              ? value.copyWith(worn: false)
              : value,
  });
}

/// Armature e scudi per la CA, e se il giocatore ha detto che cosa indossa.
({List<CompendiumEntry> entries, bool armorChosen, bool shieldChosen}) wornGear(Character c, CatalogLookup lookup) {
  final entries = <CompendiumEntry>[];
  final chosen = <WearKind>{};
  for (final kind in [WearKind.armor, WearKind.shield]) {
    final rows = [for (final i in c.play.items.values) if (wearKind(i, lookup) == kind) i];
    if (rows.any((i) => i.worn != null)) chosen.add(kind);
    final counted = rows.where(chosen.contains(kind) ? isWorn : (i) => i.containerId == null);
    entries.addAll([for (final i in counted) ?lookup(i.ref)]);
  }
  return (entries: entries, armorChosen: chosen.contains(WearKind.armor), shieldChosen: chosen.contains(WearKind.shield));
}
