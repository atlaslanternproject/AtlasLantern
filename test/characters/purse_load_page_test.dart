// F5.4 — Borsa e Carico nella scheda: − e + delle monete, numero scritto a mano, totale in
// mo, "Cambia in MO" con conferma (valore uguale), interruttore del peso delle monete
// spento all'inizio, barra del carico e avviso oltre il limite (solo avviso).
// Se fallisce: lib/features/characters/presentation/sheet/purse_section.dart e load_section.dart.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'page_harness.dart';

const _tall = Size(412, 2400);

Character _saved(FakeCharacterRepository r) => decodeCharacter('a', r.docs['a']!);

Future<FakeCharacterRepository> _open(WidgetTester t, {Map<Coin, int> purse = const {}, int strength = 10,
    Map<String, InventoryItem> items = const {}}) async {
  final repo = FakeCharacterRepository()
    ..seed(Character(
      id: 'a',
      base: CharacterBase(name: 'Bram', strength: strength),
      play: PlayState(purse: purse, items: items),
    ));
  await pumpCharacterApp(t, repo, initial: '/characters/a', size: _tall);
  await openSheetTab(t, 'borsa');
  await t.tap(find.byKey(const Key('bag-coins')));
  await t.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('monete: + e − salvano, il numero si scrive a mano, totale in mo', (t) async {
    final repo = await _open(t);
    expect(find.text('Totale: 0 mo'), findsOneWidget);
    await t.tap(find.byTooltip('Aggiungi una moneta: Oro (mo)'));
    await t.pumpAndSettle();
    expect(_saved(repo).play.coins(Coin.gp), 1);
    await t.tap(find.descendant(of: find.byKey(const Key('coin-MON002')), matching: find.text('0')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('number-input')), '25');
    await t.tap(find.byKey(const Key('number-confirm')));
    await t.pumpAndSettle();
    expect(_saved(repo).play.coins(Coin.sp), 25);
    expect(find.text('Totale: 3,5 mo'), findsOneWidget);
    await t.tap(find.byTooltip('Togli una moneta: Oro (mo)'));
    await t.pumpAndSettle();
    expect(_saved(repo).play.coins(Coin.gp), 0);
  });

  testWidgets('Cambia in MO: chiede conferma, il valore resta uguale', (t) async {
    final repo = await _open(t, purse: {Coin.pp: 3, Coin.sp: 5, Coin.cp: 7});
    expect(find.text('Totale: 30,57 mo'), findsOneWidget);
    await t.tap(find.byKey(const Key('purse-exchange')));
    await t.pumpAndSettle();
    expect(find.textContaining('Il valore totale non cambia: 30,57 mo'), findsOneWidget);
    await t.tap(find.text('Annulla'));
    await t.pumpAndSettle();
    expect(_saved(repo).play.coins(Coin.pp), 3);
    await t.tap(find.byKey(const Key('purse-exchange')));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ElevatedButton, 'Cambia in MO'));
    await t.pumpAndSettle();
    final p = _saved(repo).play;
    expect([p.coins(Coin.pp), p.coins(Coin.gp), p.coins(Coin.sp), p.coins(Coin.cp)], [0, 30, 5, 7]);
    expect(find.text('Totale: 30,57 mo'), findsOneWidget);
    expect(find.text('Già tutto in monete d\'oro'), findsOneWidget);
  });

  testWidgets('peso delle monete: spento all\'inizio; acceso entra nel carico', (t) async {
    final repo = await _open(t, purse: {Coin.gp: 100});
    final sw = find.byKey(const Key('purse-coin-weight'));
    expect(t.widget<SwitchListTile>(sw).value, isFalse);
    expect(find.text('0 / 75 kg'), findsOneWidget);
    await t.tap(sw);
    await t.pumpAndSettle();
    expect(_saved(repo).play.countCoinWeight, isTrue);
    expect(find.text('1 / 75 kg'), findsOneWidget); // 100 monete = 2 lb = 1 kg
    await t.tap(find.byKey(const Key('bag-load')));
    await t.pumpAndSettle();
    expect(find.text('1 kg di 75 kg'), findsOneWidget);
  });

  testWidgets('oltre il carico: barra piena e avviso, nessun blocco', (t) async {
    // Forza 1 → 15 lb (7,5 kg); 2 zaini da 5 lb + 1 tenda da 20 lb = 30 lb.
    final repo = await _open(t, strength: 1, items: {
      'aaaaaaaaaa': const InventoryItem(entry: EntryInstance(ref: 'OBJ094', refVersion: 1), quantity: 2),
      'bbbbbbbbbb': const InventoryItem(entry: EntryInstance(ref: 'OBJ089', refVersion: 1)),
    });
    expect(find.byKey(const Key('load-over')), findsOneWidget);
    expect(t.widget<LinearProgressIndicator>(find.byKey(const Key('load-bar'))).value, 1);
    // Si possono ancora aggiungere monete: è solo un avviso.
    await t.tap(find.byTooltip('Aggiungi una moneta: Oro (mo)'));
    await t.pumpAndSettle();
    expect(_saved(repo).play.coins(Coin.gp), 1);
  });
}
