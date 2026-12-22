// F5.2 — caso 2, SOTTO ZERO: due dispositivi senza rete usano la stessa ultima freccia o
// le stesse monete. A schermo mai negativo, i salvataggi dopo non si bloccano, e la pulizia
// sistema il server (anche gli avanzi delle righe tolte).
// Se fallisce: character_codec.dart, character_repair.dart, character_validation.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_repair.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_uses.dart';
import 'package:atlaslantern_flutter/features/characters/domain/purse_actions.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
  late Character start;
  late String arrowsId;
  setUp(() {
    start = addCoins(hero(), Coin.gp, 10);
    start = addFromCatalog(start, obj(arrows), quantity: 2, random: seeded(1));
    arrowsId = start.play.items.keys.single;
  });

  // Il server dopo che i due dispositivi si sono ricollegati.
  Json server(List<Character> devices) {
    var doc = encodeCharacter(start);
    for (final d in devices) {
      doc = applyChanges(doc, changedFields(start, d));
    }
    return doc;
  }

  test('stesse 10 mo spese su due dispositivi: a schermo 0, poi la pulizia porta il server a 0', () {
    final spend = addCoins(start, Coin.gp, -10);
    final doc = server([spend, spend]);
    expect(readCoins(doc), -10); // sul server
    final shown = decodeCharacter('c1', doc);
    expect(shown.play.coins(Coin.gp), 0); // a schermo mai negativo
    expect(validateCharacter(shown), isEmpty); // si può continuare a salvare
    final fixed = applyChanges(doc, repairFields(doc));
    expect(readCoins(fixed), 0);
    expect(repairFields(fixed), isEmpty);
  });

  test('pulizia con un incremento: le monete arrivate nel frattempo non si perdono', () {
    final doc = server([addCoins(start, Coin.gp, -10), addCoins(start, Coin.gp, -10)]); // −10
    final repair = repairFields(doc); // +10
    final meanwhile = applyChanges(doc, {'play.purse.MON004': const FieldIncrement(7)}); // −3
    expect(readCoins(applyChanges(meanwhile, repair)), 7);
  });

  test('stessa ultima freccia usata due volte: la riga sparisce, nessun numero negativo', () {
    final useTwo = consumeOne(consumeOne(start, arrowsId), arrowsId); // riga tolta
    final useOne = consumeOne(start, arrowsId); // −1
    final doc = server([useOne, useTwo, useOne]); // in un ordine qualsiasi
    final shown = decodeCharacter('c1', doc);
    expect(shown.play.items.containsKey(arrowsId), isFalse);
    final fixed = applyChanges(doc, repairFields(doc));
    expect(((fixed['play']! as Map)['items']! as Map).containsKey(arrowsId), isFalse); // avanzo tolto
  });

  test('quantità a 0 sul server (una freccia a testa da 2): riga nascosta e poi tolta', () {
    final useOne = consumeOne(start, arrowsId);
    final doc = server([useOne, useOne]);
    expect(decodeCharacter('c1', doc).play.items, isEmpty);
    expect(repairFields(doc), {'play.items.$arrowsId': fieldDelete});
  });

  test('contenitore tolto altrove: il contenuto torna "addosso"', () {
    var c = addFromCatalog(start, obj(backpack), random: seeded(5));
    final bag = c.play.items.keys.firstWhere((k) => k != arrowsId);
    c = moveItem(c, arrowsId, bag, catalog);
    var doc = encodeCharacter(c);
    doc = applyChanges(doc, {'play.items.$bag': fieldDelete}); // tolto su un altro dispositivo
    expect(repairFields(doc), {'play.items.$arrowsId.containerId': fieldDelete});
  });
}

int readCoins(Json doc) => ((doc['play']! as Map)['purse']! as Map)['MON004'] as int? ?? 0;
