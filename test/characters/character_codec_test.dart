// F5.1 — salvataggio del personaggio: andata e ritorno, dati rovinati, versioni.
// Se fallisce: lib/features/characters/domain/character_codec.dart.
import 'dart:convert';

import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_uses.dart';
import 'package:atlaslantern_flutter/features/characters/domain/purse_actions.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
  test('andata e ritorno: tutto uguale (anche passando da JSON)', () {
    var c = Character(id: 'c1', base: const CharacterBase(name: 'Lucien', strength: 8, size: CreatureSize.small));
    c = setCountCoinWeight(addCoins(c, Coin.gp, 12), true);
    c = addFromCatalog(c, obj(backpack), random: seeded(1));
    final bag = c.play.items.keys.single;
    c = addFromCatalog(c, obj(healersKit), containerId: bag, random: seeded(2));
    final kit = c.play.items.keys.firstWhere((k) => k != bag);
    c = useCharge(c, kit, catalog);
    final json = jsonDecode(jsonEncode(encodeCharacter(c))) as Map<String, Object?>;
    final back = decodeCharacter('c1', json);
    expect(encodeCharacter(back), encodeCharacter(c));
    expect(back.base.size, CreatureSize.small);
    expect(back.play.items[kit]!.containerId, bag);
    expect(back.play.items[kit]!.chargesLeft, 9);
  });

  test('dati rovinati: valori normali, righe illeggibili saltate, niente errori', () {
    final c = decodeCharacter('x', {
      'base': {'name': 7, 'strength': 99, 'size': 'enorme?'},
      'play': {
        'purse': {'MON004': -3, 'XXX': 5, 'MON001': 4},
        'items': {
          'abcdefghij': {'ref': 'OBJ090', 'quantity': 'tanti'}, // numero rovinato → 1
          'zzzzzzzzzz': {'ref': 'OBJ090', 'quantity': 0}, // pezzi finiti (F5.2) → nascosta
          'senza.rif': {'ref': 'OBJ090'}, // identificativo con un punto
          'klmnopqrst': {'quantity': 2}, // manca il riferimento
          'uvwxyz0123': 'non è una mappa',
        },
      },
    });
    expect(c.base.name, '');
    expect(c.base.strength, defaultStrength);
    expect(c.base.size, CreatureSize.medium);
    expect(c.play.purse, {Coin.cp: 4});
    expect(c.play.items.keys, ['abcdefghij']);
    expect(c.play.items['abcdefghij']!.quantity, 1);
    expect(decodeCharacter('vuoto', const {}).play.items, isEmpty);
  });

  test('documento di una versione più nuova dell\'app: riconosciuto', () {
    expect(isNewerSchema({'schema': characterSchema + 1}), isTrue);
    expect(isNewerSchema({'schema': characterSchema}), isFalse);
    expect(isNewerSchema(const {}), isFalse);
  });

  test('i campi cambiati a mano (con i punti nel percorso) si salvano in una lista', () {
    final c = addFromCatalog(hero(), obj(torch), random: seeded());
    final id = c.play.items.keys.single;
    final item = c.play.items[id]!;
    final edited = c.withItems({
      id: item.copyWith(
        entry: EntryInstance(
          ref: torch,
          refVersion: item.entry.refVersion,
          overrides: const {'data.weightLb': 2},
          baseValues: const {'data.weightLb': 1},
        ),
      ),
    });
    final enc = encodeItem(edited.play.items[id]!);
    expect(enc['overrides'], [
      {'path': 'data.weightLb', 'value': 2, 'base': 1},
    ]);
    expect(decodeItem(enc)!.entry.overrides, {'data.weightLb': 2});
  });
}
