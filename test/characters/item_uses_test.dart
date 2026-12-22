// F5.1 — usare gli oggetti: cariche, consumabili con "Annulla", ricarica, luci.
// Se fallisce: lib/features/characters/domain/inventory_uses.dart.
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_uses.dart';
import 'package:atlaslantern_flutter/features/characters/domain/item_stats.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
  test('borsa del guaritore: 10 usi, uno usato → 9; finiti → errore', () {
    var c = addFromCatalog(hero(), obj(healersKit), random: seeded());
    final id = c.play.items.keys.single;
    expect(chargesOf(c.play.items[id]!, catalog), 10);
    c = useCharge(c, id, catalog);
    expect(chargesOf(c.play.items[id]!, catalog), 9);
    for (var i = 0; i < 9; i++) {
      c = useCharge(c, id, catalog);
    }
    expect(() => useCharge(c, id, catalog), throwsStateError);
  });

  test('i pulsanti di riposo ricaricano solo gli oggetti che si ricaricano', () {
    var c = addFromCatalog(hero(), obj(healersKit), random: seeded());
    final id = c.play.items.keys.single;
    c = useCharge(c, id, catalog);
    // La borsa del guaritore non si ricarica: resta a 9 dopo tutti e tre.
    for (final e in RechargeEvent.values) {
      c = rechargeItems(c, e, catalog);
    }
    expect(chargesOf(c.play.items[id]!, catalog), 9);
  });

  test('pozione: si consuma, la riga sparisce, "Annulla" la riporta', () {
    final before = addFromCatalog(hero(), obj(potion), random: seeded());
    final id = before.play.items.keys.single;
    final after = consumeOne(before, id);
    expect(after.play.items, isEmpty);
    expect(before.play.items[id]!.quantity, 1); // "Annulla" = rimettere `before`
  });

  test('pozione: i dadi "2d4+2" vengono dai dati della voce, gli altri oggetti non curano', () {
    // Spostati dal codice ai dati il 22/12/2026 (DA-CONFERMARE n. 37): campo "healing".
    expect(obj(potion).data['healing'], '2d4+2');
    var c = addFromCatalog(hero(), obj(potion), random: seeded());
    c = addFromCatalog(c, obj(healersKit), random: seeded());
    final dice = {for (final i in c.play.items.values) i.ref: statsOf(i, catalog)?.healingDice};
    expect(dice, {potion: '2d4+2', healersKit: null});
  });

  test('frecce: una usata → 19', () {
    final c = addFromCatalog(hero(), obj(arrows), random: seeded());
    final id = c.play.items.keys.single;
    expect(consumeOne(c, id).play.items[id]!.quantity, 19);
  });

  test('torcia: accesa 60 minuti, passano 55 → 5 rimasti, spenta → null', () {
    var c = addFromCatalog(hero(), obj(torch), random: seeded());
    final id = c.play.items.keys.single;
    expect(() => lightAdvance(c, id, 10, catalog), throwsStateError); // spenta
    c = lightAdvance(lightOn(c, id, catalog), id, 55, catalog);
    expect(c.play.items[id]!.lightMinutesLeft, 5);
    expect(lightOff(c, id).play.items[id]!.lightMinutesLeft, isNull);
    expect(() => lightOn(c, addFromCatalog(c, obj(potion)).play.items.keys.last, catalog), throwsStateError);
  });
}
