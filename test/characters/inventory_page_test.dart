// F5.5 — oggetti: "Aggiungi all'inventario" dalla Biblioteca (personaggio, contenitore,
// quantità di una confezione), elenco ad albero nella scheda, quantità, Sposta (mai dentro
// sé stesso), Togli con Lucien serio (il contenuto resta), avviso contenitore pieno.
// Se fallisce: lib/features/characters/presentation/inventory/ e domain/inventory_tree.dart.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_viewer_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_tree.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';
import 'page_harness.dart';

const _tall = Size(412, 2400);

InventoryItem _row(String ref, {int q = 1, String? box}) =>
    InventoryItem(entry: EntryInstance(ref: ref, refVersion: 1), quantity: q, containerId: box);

// zaino (bag0000001) con dentro una borsa (bag0000002) che contiene una torcia; frecce addosso.
Character _packed() => Character(
      id: 'a',
      base: const CharacterBase(name: 'Bram'),
      play: PlayState(items: {
        'bag0000001': _row(backpack),
        'bag0000002': _row(pouch, box: 'bag0000001'),
        'torch00001': _row(torch, box: 'bag0000002'),
        'arrows0001': _row(arrows, q: 20),
      }),
    );

Character _saved(FakeCharacterRepository r) => decodeCharacter('a', r.docs['a']!);

Widget _viewer(String id) => Scaffold(body: Center(child: EntryViewerActions(entry: obj(id))));

void main() {
  test('albero: contenitori seguiti dal contenuto; mai spostare dentro sé stesso', () {
    final c = _packed();
    final rows = inventoryRows(c, (i) => i.ref);
    expect([for (final r in rows) (r.id, r.depth)],
        [('arrows0001', 0), ('bag0000001', 0), ('bag0000002', 1), ('torch00001', 2)]);
    expect(moveTargets(c, 'bag0000001', catalog), isEmpty); // la borsa è dentro lo zaino
    expect(moveTargets(c, 'arrows0001', catalog), unorderedEquals(['bag0000001', 'bag0000002']));
  });

  testWidgets('Biblioteca: senza personaggi spiega di crearne uno', (t) async {
    await pumpCharacterApp(t, FakeCharacterRepository(), home: _viewer(arrows));
    await t.tap(find.byKey(const Key('viewer-add')));
    await t.pumpAndSettle();
    expect(find.textContaining('serve un personaggio'), findsOneWidget);
  });

  testWidgets('Biblioteca: scegli personaggio e contenitore, 20 frecce di partenza', (t) async {
    final repo = FakeCharacterRepository()
      ..seed(const Character(id: 'z', base: CharacterBase(name: 'Zed')))
      ..seed(_packed());
    await pumpCharacterApp(t, repo, home: _viewer(arrows), size: _tall);
    await t.tap(find.byKey(const Key('viewer-add')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-character-a')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('add-where-bag0000001')));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('add-quantity')), matching: find.text('20')), findsOneWidget);
    await t.tap(find.byKey(const Key('add-confirm')));
    await t.pumpAndSettle();
    expect(find.textContaining('Aggiunto: 20 ×'), findsOneWidget);
    final added = _saved(repo).play.items.values.where((i) => i.ref == arrows && i.containerId == 'bag0000001');
    expect(added.single.quantity, 20);
    expect(decodeCharacter('z', repo.docs['z']!).play.items, isEmpty);
  });

  testWidgets('scheda: righe ad albero, quantità, Sposta, Togli (il contenuto resta)', (t) async {
    final repo = FakeCharacterRepository()..seed(_packed());
    await pumpCharacterApp(t, repo, initial: '/characters/a', size: _tall);
    await openSheetTab(t, 'borsa');
    expect(find.byKey(const Key('inventory-row-torch00001')), findsOneWidget);
    // Quantità: + sulle frecce.
    await t.tap(find.byKey(const Key('inventory-row-arrows0001')));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Aggiungi un pezzo'));
    await t.pumpAndSettle();
    expect(_saved(repo).play.items['arrows0001']!.quantity, 21);
    // Sposta le frecce nella borsa.
    await t.tap(find.byKey(const Key('item-move')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('move-bag0000002')));
    await t.pumpAndSettle();
    expect(_saved(repo).play.items['arrows0001']!.containerId, 'bag0000002');
    await t.tap(find.text('Chiudi'));
    await t.pumpAndSettle();
    // Togli lo zaino: Lucien serio; la borsa resta e va addosso.
    await t.tap(find.byKey(const Key('inventory-row-bag0000001')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('item-remove')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('popup-lucien')), findsOneWidget);
    await t.tap(find.widgetWithText(ElevatedButton, 'Togli dall\'inventario'));
    await t.pumpAndSettle();
    final items = _saved(repo).play.items;
    expect(items.containsKey('bag0000001'), isFalse);
    expect(items['bag0000002']!.containerId, isNull);
    expect(find.byKey(const Key('inventory-row-bag0000001')), findsNothing);
  });

  testWidgets('contenitore troppo pieno: solo un avviso', (t) async {
    // Borsa da 6 lb con 10 torce da 1 lb dentro.
    final repo = FakeCharacterRepository()
      ..seed(Character(id: 'a', base: const CharacterBase(name: 'Bram'), play: PlayState(items: {
        'bag0000002': _row(pouch),
        'torch00001': _row(torch, q: 10, box: 'bag0000002'),
      })));
    await pumpCharacterApp(t, repo, initial: '/characters/a', size: _tall);
    await openSheetTab(t, 'borsa');
    expect(find.byKey(const Key('inventory-full-bag0000002')), findsOneWidget);
  });
}
