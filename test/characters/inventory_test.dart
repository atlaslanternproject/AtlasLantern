// F5.1 — inventario: aggiungere, spostare, togliere, peso, carico e avvisi.
// Se fallisce: lib/features/characters/domain/inventory_actions.dart o inventory_weight.dart.
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_weight.dart';
import 'package:atlaslantern_flutter/features/characters/domain/item_ids.dart';
import 'package:atlaslantern_flutter/features/characters/domain/purse_actions.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
  test('aggiungere: una confezione del manuale e righe uguali sommate', () {
    var c = addFromCatalog(hero(), obj(arrows), random: seeded());
    expect(c.play.items.values.single.quantity, 20); // 20 frecce, non 1
    c = addFromCatalog(c, obj(arrows), quantity: 10);
    expect(c.play.items.length, 1);
    expect(c.play.items.values.single.quantity, 30);
    expect(isValidItemId(c.play.items.keys.single), isTrue);
  });

  test('peso: le frecce pesano 1 lb ogni 20, lo zaino 5 lb', () {
    var c = addFromCatalog(hero(), obj(arrows), quantity: 40, random: seeded());
    c = addFromCatalog(c, obj(backpack), random: seeded(2));
    expect(totalLoadLb(c, catalog), closeTo(7, 0.0001));
  });

  test('contenitori: dentro, anche una borsa nello zaino; mai dentro sé stesso', () {
    var c = addFromCatalog(hero(), obj(backpack), random: seeded(1));
    c = addFromCatalog(c, obj(pouch), random: seeded(2));
    c = addFromCatalog(c, obj(healersKit), random: seeded(3));
    final ids = {for (final e in c.play.items.entries) e.value.ref: e.key};
    c = moveItem(c, ids[pouch]!, ids[backpack], catalog);
    c = moveItem(c, ids[healersKit]!, ids[pouch], catalog);
    expect(contentsWeightLb(c, ids[backpack]!, catalog), 4); // borsa 1 + borsa del guaritore 3
    expect(() => moveItem(c, ids[backpack]!, ids[pouch], catalog), throwsStateError); // giro
    expect(() => moveItem(c, ids[pouch]!, ids[healersKit], catalog), throwsStateError); // non contenitore
  });

  test('togliere un contenitore non fa sparire il contenuto', () {
    var c = addFromCatalog(hero(), obj(backpack), random: seeded(1));
    c = addFromCatalog(c, obj(torch), random: seeded(2));
    final bag = c.play.items.entries.firstWhere((e) => e.value.ref == backpack).key;
    final t = c.play.items.entries.firstWhere((e) => e.value.ref == torch).key;
    c = removeItem(moveItem(c, t, bag, catalog), bag);
    expect(c.play.items.keys, [t]);
    expect(c.play.items[t]!.containerId, isNull);
  });

  test('avvisi: zaino troppo pieno e carico superato (solo avvisi)', () {
    var c = addFromCatalog(hero(strength: 1), obj(backpack), random: seeded(1)); // porta 15 lb
    final bag = c.play.items.keys.single;
    c = addFromCatalog(c, obj(arrows), quantity: 640, containerId: bag, random: seeded(2)); // 32 lb
    final codes = inventoryNotices(c, catalog).map((n) => n.code).toList();
    expect(codes, containsAll(['overloaded', 'container_full:$bag']));
  });

  test('monete: il peso conta solo con l\'interruttore acceso (spento all\'inizio)', () {
    var c = addCoins(hero(), Coin.gp, 150);
    expect(c.play.countCoinWeight, isFalse);
    expect(totalLoadLb(c, catalog), 0);
    c = setCountCoinWeight(c, true);
    expect(totalLoadLb(c, catalog), 3); // 150 monete = 3 lb
  });

  test('monete: mai sotto 0, "Cambia in MO" non cambia il valore', () {
    var c = addCoins(addCoins(addCoins(hero(), Coin.pp, 3), Coin.sp, 5), Coin.cp, 7);
    expect(() => addCoins(c, Coin.gp, -1), throwsStateError);
    c = exchangePurseToGold(c);
    expect(c.play.purse, {Coin.gp: 30, Coin.sp: 5, Coin.cp: 7});
  });

  test('oggetto non più nel catalogo: avviso, il resto funziona', () {
    var c = addFromCatalog(hero(), obj(torch), random: seeded());
    final id = c.play.items.keys.single;
    final gone = c.play.items[id]!.copyWith();
    c = c.withItems({id: gone, ...c.play.items});
    final codes = inventoryNotices(c, (ref) => null).map((n) => n.code);
    expect(codes, ['$missingEntryNotice:$id']);
    expect(totalLoadLb(c, (ref) => null), 0);
  });
}
