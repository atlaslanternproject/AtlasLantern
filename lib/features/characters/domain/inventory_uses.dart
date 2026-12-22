// PERSONAGGI — usare gli oggetti (F5.1, 22/12/2026).
// - Usa una carica (REG033): scala una carica; le cariche piene si salvano come null.
// - Consuma (REG034): toglie un pezzo; all'ultimo la riga sparisce (es. la pozione).
// - Ricarica (REG033): i pulsanti "Riposo breve / Riposo lungo / È l'alba" (decisione del
//   22/12/2026) per ora ricaricano SOLO gli oggetti: PF e Dadi Vita arrivano con la scheda.
// - Luce (REG037): accendi, fai passare i minuti a mano, spegni.
// La conferma e "Annulla" stanno nell'interfaccia: qui ogni azione dà un personaggio nuovo
// e "Annulla" rimette quello di prima. Solo Dart puro.
import '../../../rules/rules.dart';
import 'character.dart';
import 'inventory_actions.dart';
import 'inventory_item.dart';
import 'item_stats.dart';

/// Cariche rimaste di una riga (piene se mai usate); null se l'oggetto non ne ha.
int? chargesOf(InventoryItem item, CatalogLookup lookup) {
  final max = statsOf(item, lookup)?.maxCharges;
  return max == null ? null : (item.chargesLeft ?? max).clamp(0, max);
}

/// Usa una carica della riga [itemId].
Character useCharge(Character c, String itemId, CatalogLookup lookup) {
  final item = _item(c, itemId);
  final stats = statsOf(item, lookup);
  final max = stats?.maxCharges;
  if (stats == null || max == null) throw StateError('$itemId non ha cariche');
  final left = Charges(current: chargesOf(item, lookup)!, max: max, recharge: stats.recharge).spend().current;
  return c.withItems({...c.play.items, itemId: item.copyWith(chargesLeft: left)});
}

/// Consuma un pezzo della riga [itemId] (all'ultimo la riga si toglie).
Character consumeOne(Character c, String itemId) {
  final item = _item(c, itemId);
  return setQuantity(c, itemId, Consumable(item.quantity).use().quantity);
}

/// Ricarica gli oggetti dopo [event]. Solo gli oggetti: niente PF né Dadi Vita.
Character rechargeItems(Character c, RechargeEvent event, CatalogLookup lookup) {
  final items = Map.of(c.play.items);
  for (final e in c.play.items.entries) {
    final stats = statsOf(e.value, lookup);
    final max = stats?.maxCharges;
    if (stats == null || max == null || e.value.chargesLeft == null) continue;
    final after = Charges(current: chargesOf(e.value, lookup)!, max: max, recharge: stats.recharge).after(event);
    if (after.current == max) items[e.key] = e.value.copyWith(chargesLeft: null);
  }
  return c.withItems(items);
}

/// Accende la luce della riga [itemId] (durata piena dai dati).
Character lightOn(Character c, String itemId, CatalogLookup lookup) {
  final item = _item(c, itemId);
  final minutes = statsOf(item, lookup)?.lightMinutes;
  if (minutes == null) throw StateError('$itemId non fa luce');
  return c.withItems({...c.play.items, itemId: item.copyWith(lightMinutesLeft: minutes)});
}

/// Passano [minutes] minuti per la luce accesa della riga [itemId] (contatore a mano).
Character lightAdvance(Character c, String itemId, int minutes, CatalogLookup lookup) {
  final item = _item(c, itemId);
  final total = statsOf(item, lookup)?.lightMinutes;
  final left = item.lightMinutesLeft;
  if (total == null || left == null) throw StateError('$itemId non è accesa');
  final timer = LightTimer(durationMinutes: total, remainingMinutes: left.clamp(0, total)).advance(minutes);
  return c.withItems({...c.play.items, itemId: item.copyWith(lightMinutesLeft: timer.remainingMinutes)});
}

/// Spegne la luce della riga [itemId].
Character lightOff(Character c, String itemId) =>
    c.withItems({...c.play.items, itemId: _item(c, itemId).copyWith(lightMinutesLeft: null)});

InventoryItem _item(Character c, String id) =>
    c.play.items[id] ?? (throw StateError('riga $id non trovata'));
