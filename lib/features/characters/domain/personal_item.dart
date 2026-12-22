// PERSONAGGI — "Oggetto personale" (F5.5b, 22/12/2026, decisione del proprietario):
// un oggetto scritto dal giocatore (nome, peso, quantità) che vive SOLO nell'inventario di
// quel personaggio e MAI nella Biblioteca. È una riga dell'inventario con il riferimento
// fisso [personalItemRef] e i suoi dati in [PersonalItem]: pesa nel carico e può stare in
// un contenitore, ma non è un contenitore e non ha usi (scelta semplice, DA-CONFERMARE).
// Solo Dart puro.
import 'dart:math';

import '../../../compendium/domain/entry_instance.dart';
import 'character.dart';
import 'character_limits.dart';
import 'inventory_item.dart';
import 'item_ids.dart';

/// Riferimento fisso delle righe personali (non è un codice della Biblioteca: non cambiarlo).
const String personalItemRef = 'PERSONAL';

class PersonalItem {
  const PersonalItem({required this.name, this.weightLb = 0});

  /// Nome scritto dal giocatore (massimo 40 caratteri).
  final String name;

  /// Peso di UN pezzo in libbre (a schermo kg o lb secondo le Impostazioni).
  final double weightLb;
}

/// Il nome e il peso vanno bene per essere salvati.
bool isValidPersonal(PersonalItem p) =>
    p.name.trim().isNotEmpty &&
    p.name.length <= maxCharacterNameLength &&
    p.weightLb.isFinite &&
    p.weightLb >= 0 &&
    p.weightLb <= maxPersonalWeightLb;

/// Aggiunge un oggetto personale (sempre una riga nuova).
Character addPersonalItem(Character c, PersonalItem item,
    {int quantity = 1, String? containerId, Random? random}) {
  if (!isValidPersonal(item)) throw StateError('oggetto personale non valido');
  if (quantity < 1 || quantity > maxItemQuantity) throw StateError('quantità non valida: $quantity');
  final items = Map.of(c.play.items);
  if (items.length >= maxInventoryItems) throw StateError('inventario pieno');
  var id = newItemId(random);
  while (items.containsKey(id)) {
    id = newItemId(random);
  }
  items[id] = InventoryItem(
    entry: const EntryInstance(ref: personalItemRef, refVersion: 1),
    quantity: quantity,
    containerId: containerId,
    personal: PersonalItem(name: item.name.trim(), weightLb: item.weightLb),
  );
  return c.withItems(items);
}

/// Cambia nome e peso dell'oggetto personale [itemId].
Character editPersonalItem(Character c, String itemId, PersonalItem item) {
  final row = c.play.items[itemId];
  if (row?.personal == null) throw StateError('$itemId non è un oggetto personale');
  if (!isValidPersonal(item)) throw StateError('oggetto personale non valido');
  return c.withItems({
    ...c.play.items,
    itemId: row!.copyWith(personal: PersonalItem(name: item.name.trim(), weightLb: item.weightLb)),
  });
}
