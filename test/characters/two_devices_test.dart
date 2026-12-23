// F5.1 — due dispositivi sullo stesso personaggio (telefono senza connessione + PC).
// Si salvano solo i campi cambiati (character_changes.dart); il "server finto" li applica
// come Firestore update(). Se fallisce: lib/features/characters/domain/character_changes.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_uses.dart';
import 'package:atlaslantern_flutter/features/characters/domain/purse_actions.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
  // Situazione di partenza uguale sui due dispositivi: 20 frecce, una torcia, 10 mo.
  late Character start;
  late String arrowsId;
  late String torchId;
  setUp(() {
    start = addCoins(hero(), Coin.gp, 10);
    start = addFromCatalog(start, obj(arrows), random: seeded(1));
    start = addFromCatalog(start, obj(torch), random: seeded(2));
    arrowsId = start.play.items.entries.firstWhere((e) => e.value.ref == arrows).key;
    torchId = start.play.items.entries.firstWhere((e) => e.value.ref == torch).key;
  });

  Character merge(List<Character> devices) {
    var server = encodeCharacter(start);
    for (final d in devices) {
      server = applyChanges(server, changedFields(start, d));
    }
    return decodeCharacter(start.id, server);
  }

  test('nessun cambiamento → niente da scrivere', () {
    expect(changedFields(start, start), isEmpty);
  });

  test('campi diversi: si tengono tutti e due i cambiamenti', () {
    final phone = lightOn(start, torchId, catalog); // senza connessione accende la torcia
    final pc = setCountCoinWeight(start, true); // intanto il PC accende il peso delle monete
    final both = merge([phone, pc]);
    expect(both.play.items[torchId]!.lightMinutesLeft, 60);
    expect(both.play.countCoinWeight, isTrue);
  });

  test('quantità e monete si sommano: una freccia a testa → 18; +5 mo e −3 mo → 12', () {
    final phone = addCoins(consumeOne(start, arrowsId), Coin.gp, 5);
    final pc = addCoins(consumeOne(start, arrowsId), Coin.gp, -3);
    final both = merge([phone, pc]);
    expect(both.play.items[arrowsId]!.quantity, 18);
    expect(both.play.coins(Coin.gp), 12);
  });

  test('oggetti aggiunti su tutti e due: ci sono entrambi (identificativi casuali)', () {
    final phone = addFromCatalog(start, obj(potion), random: seeded(10));
    final pc = addFromCatalog(start, obj(healersKit), random: seeded(20));
    final refs = merge([phone, pc]).play.items.values.map((i) => i.ref);
    expect(refs, containsAll([arrows, torch, potion, healersKit]));
  });

  test('stesso campo cambiato su tutti e due: vince l\'ultimo che arriva', () {
    final phone = start.copyWith(base: start.base.copyWith(name: 'Dal telefono'));
    final pc = start.copyWith(base: start.base.copyWith(name: 'Dal PC'));
    expect(merge([pc, phone]).base.name, 'Dal telefono'); // il telefono si ricollega dopo
  });

  test('oggetto tolto su uno e usato sull\'altro: resta tolto, nessun errore', () {
    final phone = removeItem(start, arrowsId);
    final pc = consumeOne(start, arrowsId);
    final both = merge([phone, pc]);
    expect(both.play.items.containsKey(arrowsId), isFalse);
    expect(both.play.items.containsKey(torchId), isTrue);
  });

  test('le monete restano una differenza anche da e verso 0', () {
    final spent = addCoins(start, Coin.gp, -10);
    expect(changedFields(start, spent), {'play.purse.MON004': const FieldIncrement(-10)});
    expect(changedFields(spent, start), {'play.purse.MON004': const FieldIncrement(10)});
  });
}
