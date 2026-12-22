// F5.2 — caso 3, ANNULLA: toglie solo quell'azione, senza cancellare quello che è arrivato
// nel frattempo da un altro dispositivo. Se fallisce: character_undo.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_undo.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_uses.dart';
import 'package:atlaslantern_flutter/features/characters/domain/purse_actions.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';

void main() {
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

  /// Telefono: [action]; poi arriva dal PC [other]; poi il telefono preme "Annulla".
  (Character, UndoPlan) run(Character Function(Character) action, Character Function(Character) other) {
    final after = action(start);
    var doc = applyChanges(encodeCharacter(start), changedFields(start, after));
    final pc = other(decodeCharacter(start.id, doc));
    doc = applyChanges(doc, changedFields(decodeCharacter(start.id, doc), pc));
    final current = decodeCharacter(start.id, doc);
    final plan = undoPlan(before: start, after: after, current: current);
    return (decodeCharacter(start.id, applyChanges(doc, plan.fields)), plan);
  }

  test('freccia usata, intanto il PC ne usa un\'altra: Annulla → 19 (non 20)', () {
    final (end, plan) = run((c) => consumeOne(c, arrowsId), (c) => consumeOne(c, arrowsId));
    expect(end.play.items[arrowsId]!.quantity, 19);
    expect(plan.skipped, isEmpty);
  });

  test('torcia accesa, intanto il PC aggiunge 5 mo: Annulla spegne e le 5 mo restano', () {
    final (end, _) = run((c) => lightOn(c, torchId, catalog), (c) => addCoins(c, Coin.gp, 5));
    expect(end.play.items[torchId]!.lightMinutesLeft, isNull);
    expect(end.play.coins(Coin.gp), 15);
  });

  test('nome cambiato, intanto il PC lo cambia ancora: Annulla non tocca il nome del PC', () {
    final (end, plan) = run(
      (c) => c.copyWith(base: c.base.copyWith(name: 'Telefono')),
      (c) => c.copyWith(base: c.base.copyWith(name: 'PC')),
    );
    expect(end.base.name, 'PC');
    expect(plan.skipped, ['base.name']); // l'interfaccia dice "annullato in parte"
  });

  test('riga tolta e Annulla: la riga torna com\'era', () {
    final (end, _) = run((c) => removeItem(c, torchId), (c) => addCoins(c, Coin.cp, 1));
    expect(end.play.items[torchId]!.ref, torch);
    expect(end.play.coins(Coin.cp), 1);
  });

  test('"Cambia in MO" annullato mentre il PC spendeva 1 mo: le monete tornano, meno quella spesa', () {
    start = addCoins(start, Coin.sp, 25); // 10 mo + 25 ma
    final (end, _) = run(exchangePurseToGold, (c) => addCoins(c, Coin.gp, -1));
    expect(end.play.coins(Coin.gp), 9);
    expect(end.play.coins(Coin.sp), 25);
  });

  test('il risultato si vede subito anche sul dispositivo (applyToCharacter)', () {
    final after = consumeOne(start, arrowsId);
    final plan = undoPlan(before: start, after: after, current: after);
    expect(applyToCharacter(after, plan.fields).play.items[arrowsId]!.quantity, 20);
  });
}
