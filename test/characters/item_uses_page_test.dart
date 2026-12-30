// F5.6 — usi nella scheda: carica con "Annulla", pozione che sparisce e mostra 2d4+2
// (senza tirare i dadi) con "Annulla" che la rimette, torcia accesa e salvata fino a
// spegnersi, Riposi che ricaricano SOLO gli oggetti (e lo dicono) con "Annulla".
// Se fallisce: lib/features/characters/presentation/inventory/item_use_actions.dart e
// presentation/sheet/rest_section.dart.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';
import 'page_harness.dart';

const _tall = Size(412, 2400);

Character _saved(FakeCharacterRepository r) => decodeCharacter('a', r.docs['a']!);

Future<FakeCharacterRepository> _open(WidgetTester t, Map<String, InventoryItem> items) async {
  final repo = FakeCharacterRepository()
    ..seed(Character(id: 'a', base: const CharacterBase(name: 'Bram'), play: PlayState(items: items)));
  await pumpCharacterApp(t, repo, initial: '/characters/a', size: _tall);
  await openSheetTab(t, 'borsa');
  return repo;
}

InventoryItem _row(String ref, {int q = 1, int? charges, Map<String, Object?> overrides = const {}}) =>
    InventoryItem(entry: EntryInstance(ref: ref, refVersion: 1, overrides: overrides), quantity: q, chargesLeft: charges);

Future<void> _openRow(WidgetTester t, String id) async {
  await t.tap(find.byKey(Key('inventory-row-$id')));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('carica: 10 → 9, Annulla la rimette', (t) async {
    final repo = await _open(t, {'kit0000001': _row(healersKit)});
    await _openRow(t, 'kit0000001');
    expect(find.text('Usi rimasti: 10 di 10'), findsOneWidget);
    await t.tap(find.byKey(const Key('item-use-charge')));
    await t.pumpAndSettle();
    expect(find.text('Una carica in meno: ne restano 9 di 10.'), findsOneWidget);
    expect(_saved(repo).play.items['kit0000001']!.chargesLeft, 9);
    await t.tap(find.byKey(const Key('item-undo')));
    await t.pumpAndSettle();
    expect(find.text('Annullato.'), findsOneWidget);
    expect(_saved(repo).play.items['kit0000001']!.chargesLeft, isNull); // di nuovo piene
  });

  testWidgets('pozione: sparisce, mostra 2d4+2, Annulla la rimette', (t) async {
    final repo = await _open(t, {'pot0000001': _row(potion)});
    await _openRow(t, 'pot0000001');
    await t.tap(find.byKey(const Key('item-use-consume')));
    await t.pumpAndSettle();
    expect(find.textContaining('Recuperi 2d4+2 punti ferita'), findsOneWidget);
    expect(find.textContaining('Era l\'ultimo'), findsOneWidget);
    expect(_saved(repo).play.items, isEmpty);
    expect(find.byKey(const Key('inventory-row-pot0000001')), findsNothing);
    await t.tap(find.byKey(const Key('item-undo')));
    await t.pumpAndSettle();
    expect(_saved(repo).play.items['pot0000001']!.quantity, 1);
    expect(find.byKey(const Key('inventory-row-pot0000001')), findsOneWidget);
  });

  testWidgets('torcia: accesa e salvata, passa il tempo, si spegne, butta via', (t) async {
    final repo = await _open(t, {'tor0000001': _row(torch, q: 3)});
    await _openRow(t, 'tor0000001');
    await t.tap(find.byKey(const Key('item-light-on')));
    await t.pumpAndSettle();
    expect(_saved(repo).play.items['tor0000001']!.lightMinutesLeft, 60);
    expect(find.text('Resta: 1 ora'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.byKey(const Key('item-light-pass')));
      await t.pumpAndSettle();
    }
    expect(find.text('Si è spenta.'), findsOneWidget);
    expect(_saved(repo).play.items['tor0000001']!.lightMinutesLeft, 0);
    await t.tap(find.byKey(const Key('item-light-burnt')));
    await t.pumpAndSettle();
    final row = _saved(repo).play.items['tor0000001']!;
    expect((row.quantity, row.lightMinutesLeft), (2, null));
  });

  testWidgets('Riposi: dicono che ricaricano solo gli oggetti; ricarica e Annulla', (t) async {
    final repo = await _open(t, {
      // Borsa del guaritore: si ricarica solo con un campo cambiato a mano (nessun oggetto
      // SRD di oggi ha una ricarica).
      'kit0000001': _row(healersKit, charges: 3, overrides: {'data.recharge': 'longRest'}),
      'kit0000002': _row(healersKit, charges: 4),
    });
    await openSheetTab(t, 'scheda'); // i riposi stanno nella Scheda (30/12/2026)
    // Dal 26/12/2026 la scheda ha anche le 6 caratteristiche: i riposi stanno più giù.
    await t.scrollUntilVisible(find.byKey(const Key('rest-short')), 300,
        scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('rest-only-items')), findsOneWidget);
    await t.tap(find.byKey(const Key('rest-short')));
    await t.pumpAndSettle();
    expect(find.text('Nessun oggetto da ricaricare.'), findsOneWidget);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('rest-long')));
    await t.pumpAndSettle();
    expect(find.textContaining('1 oggetto ricaricato.'), findsOneWidget);
    expect(_saved(repo).play.items['kit0000001']!.chargesLeft, isNull);
    expect(_saved(repo).play.items['kit0000002']!.chargesLeft, 4);
    await t.tap(find.byKey(const Key('rest-undo')));
    await t.pumpAndSettle();
    expect(_saved(repo).play.items['kit0000001']!.chargesLeft, 3);
  });
}
