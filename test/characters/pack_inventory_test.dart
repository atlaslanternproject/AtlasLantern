// Dotazioni nell'inventario (24/12/2026): arriva il contenitore con dentro i singoli
// oggetti, la dotazione non diventa una riga e il peso si conta una volta sola.
// Capacità (23/12/2026): quello che non ci sta nello zaino (30 lb) resta addosso, la riga
// più pesante per prima, e il peso totale non cambia.
// Se fallisce: lib/features/characters/domain/pack_actions.dart.
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_weight.dart';
import 'package:atlaslantern_flutter/features/characters/domain/pack_actions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

const burglar = 'OBJ034'; // scassinatore: zaino + 10 oggetti, 42 lb
const diplomat = 'OBJ030'; // diplomatico: forziere + 10 oggetti, 39 lb
const rations = 'OBJ075'; // razioni: 2 lb l'una
const costume = 'OBJ026'; // costume: 4 lb

// Per ogni dotazione: peso dell'SRD (lb) e righe che restano addosso.
const packs = {
  'OBJ029': (55.0, {rations: 10}), // avventuriero
  'OBJ030': (39.0, <String, int>{}), // diplomatico: il forziere ha solo i piedi cubi
  'OBJ031': (55.0, {rations: 10}), // esploratore
  'OBJ032': (58.5, {rations: 9, costume: 3}), // intrattenitore
  'OBJ033': (29.0, <String, int>{}), // sacerdote
  'OBJ034': (42.0, {rations: 5}), // scassinatore
  'OBJ035': (22.0, <String, int>{}), // studioso
};

void main() {
  test('scassinatore: zaino col contenuto, le razioni addosso, peso 42 lb una volta sola', () {
    final c = addPackFromCatalog(hero(), obj(burglar), catalog, random: seeded());
    final rows = c.play.items;
    expect(rows.values.where((i) => i.ref == burglar), isEmpty); // la dotazione non è una riga
    final box = rows.entries.singleWhere((e) => e.value.ref == backpack);
    expect(box.value.containerId, isNull); // addosso
    final inside = rows.values.where((i) => i.containerId == box.key).toList();
    expect(inside.length, 9); // le 5 razioni (10 lb) non ci stanno: addosso
    expect(rows.values.singleWhere((i) => i.ref == rations).containerId, isNull);
    expect(inside.firstWhere((i) => i.ref == 'OBJ018').quantity, 10); // 10 candele
    expect(inside.firstWhere((i) => i.ref == 'OBJ063').quantity, 7); // 7 ampolle di olio
    expect(totalLoadLb(c, catalog), 42);
    expect(contentsWeightLb(c, box.key, catalog), 27); // 42 - zaino 5 - razioni 10
  });

  test('diplomatico: tutto dentro il forziere', () {
    final c = addPackFromCatalog(hero(), obj(diplomat), catalog, random: seeded());
    final box = c.play.items.entries.singleWhere((e) => e.value.ref == 'OBJ047');
    expect(c.play.items.values.where((i) => i.containerId == box.key).length, 10);
    expect(totalLoadLb(c, catalog), 39);
  });

  test('uno zaino già addosso non si somma: ogni dotazione ha il suo contenitore', () {
    var c = addFromCatalog(hero(), obj(backpack), random: seeded(1));
    c = addPackFromCatalog(c, obj(burglar), catalog, quantity: 2, random: seeded(2));
    final boxes = c.play.items.entries.where((e) => e.value.ref == backpack).toList();
    expect(boxes.length, 3);
    expect(boxes.every((b) => b.value.quantity == 1), isTrue);
    expect(totalLoadLb(c, catalog), 5 + 42 * 2);
  });

  test('dentro un contenitore scelto; oggetto mancante = nessuna aggiunta', () {
    var c = addFromCatalog(hero(), obj('OBJ011'), random: seeded(1)); // barile
    final barrel = c.play.items.keys.single;
    c = addPackFromCatalog(c, obj(burglar), catalog, containerId: barrel, random: seeded(2));
    expect(c.play.items.values.singleWhere((i) => i.ref == backpack).containerId, barrel);
    expect(contentsWeightLb(c, barrel, catalog), 32); // le razioni sono addosso, non nel barile
    expect(c.play.items.values.singleWhere((i) => i.ref == rations).containerId, isNull);
    expect(() => addPackFromCatalog(hero(), obj(burglar), (id) => id == backpack ? obj(id) : null),
        throwsStateError);
  });

  test('tutte e 7 le dotazioni: il contenitore non supera la capacità, il peso resta quello SRD', () {
    for (final MapEntry(key: id, value: (lb, outside)) in packs.entries) {
      final c = addPackFromCatalog(hero(), obj(id), catalog, random: seeded());
      expect(totalLoadLb(c, catalog), lb, reason: id);
      final contents = packContents(obj(id));
      final box = c.play.items.entries.singleWhere((e) => e.value.ref == contents.first.$1);
      final cap = (obj(contents.first.$1).data['capacityLb'] as num?)?.toDouble();
      if (cap != null) expect(contentsWeightLb(c, box.key, catalog), lessThanOrEqualTo(cap), reason: id);
      final out = {
        for (final i in c.play.items.values)
          if (i.containerId == null && i.ref != contents.first.$1) i.ref: i.quantity,
      };
      expect(out, outside, reason: id);
      expect(splitPack(obj(id), catalog).outside.length, outside.length, reason: id);
    }
  });
}
