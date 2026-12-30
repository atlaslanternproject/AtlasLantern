// F5.7 — controllo finale delle pagine nuove (Taverna e scheda con borsa, carico,
// inventario, oggetto personale, torcia accesa, riposi): telefono stretto (320 px) con
// testo al 200%, telefono normale, computer; tema scuro e chiaro; animazioni ridotte
// (sempre nei test). Niente esce dallo schermo, ogni area toccabile è almeno 48 px e ha un
// nome per il lettore di schermo. Anche i pop-up nuovi al 200%.
// Se fallisce: il widget indicato in lib/features/characters/presentation/.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/personal_item.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';
import 'page_harness.dart';

InventoryItem _row(String ref, {int q = 1, String? box, int? light}) => InventoryItem(
  entry: EntryInstance(ref: ref, refVersion: 1),
  quantity: q,
  containerId: box,
  lightMinutesLeft: light,
);

/// Personaggio "pieno": monete grandi, contenitori annidati, oggetto personale, torcia accesa.
Character richCharacter() => Character(
  id: 'a',
  base: const CharacterBase(name: 'Aurelia della Torre Spezzata', strength: 3, size: CreatureSize.small),
  play: PlayState(
    purse: const {Coin.pp: 1234567, Coin.gp: 9999999, Coin.sp: 55, Coin.cp: 7},
    countCoinWeight: true,
    items: {
      'bag0000001': _row(backpack),
      'bag0000002': _row(pouch, box: 'bag0000001'),
      'tor0000001': _row(torch, q: 9999, box: 'bag0000002', light: 5),
      'kit0000001': _row(healersKit),
      'pot0000001': _row(potion, q: 3),
      'per0000001': const InventoryItem(
        entry: EntryInstance(ref: personalItemRef, refVersion: 1),
        personal: PersonalItem(name: 'Lettera sigillata della nonna Ilse', weightLb: 0.1),
      ),
    },
  ),
);

FakeCharacterRepository _repo() => FakeCharacterRepository()
  ..seed(richCharacter())
  ..seed(
    const Character(
      id: 'b',
      base: CharacterBase(name: 'Bram'),
    ),
  );

Future<void> _checkPage(WidgetTester t) async {
  expect(t.takeException(), isNull); // nessun "overflow" o errore di disegno
  await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
}

/// Lo scorrimento della pagina (l'elenco si costruisce solo dove si guarda).
ScrollPosition _page(WidgetTester t) => t
    .state<ScrollableState>(find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first)
    .position;

/// Controlla tutta la pagina, dall'alto in basso, un pezzo di schermo alla volta.
Future<void> _checkWholePage(WidgetTester t) async {
  while (true) {
    await _checkPage(t);
    final pos = _page(t);
    if (pos.pixels >= pos.maxScrollExtent) break;
    pos.jumpTo((pos.pixels + pos.viewportDimension * 0.8).clamp(0, pos.maxScrollExtent));
    await t.pumpAndSettle();
  }
}

void main() {
  const formats = [
    ('telefono stretto, testo 200%', Size(320, 5000), 2.0),
    ('telefono', Size(412, 4000), 1.0),
    ('computer', Size(1280, 3000), 1.0),
  ];
  for (final theme in [ThemeMode.dark, ThemeMode.light]) {
    for (final (name, size, scale) in formats) {
      testWidgets('${theme.name}, $name: Taverna e scheda senza problemi', (t) async {
        final semantics = t.ensureSemantics();
        await pumpCharacterApp(t, _repo(), size: size, textScale: scale, theme: theme);
        await _checkWholePage(t);
        _page(t).jumpTo(0);
        await t.pumpAndSettle();
        await t.tap(find.text('Aurelia della Torre Spezzata'));
        await t.pumpAndSettle();
        await _checkWholePage(t);
        expect(find.byKey(const Key('rest-only-items')), findsOneWidget); // arrivati in fondo
        for (final tab in ['magia', 'privilegi', 'storia']) {
          await openSheetTab(t, tab);
          await _checkWholePage(t);
        }
        await openSheetTab(t, 'borsa');
        final scrollable = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
        await t.scrollUntilVisible(find.byKey(const Key('load-over')), 300, scrollable: scrollable);
        expect(find.byKey(const Key('load-over')), findsOneWidget);
        _page(t).jumpTo(0);
        await t.pumpAndSettle();
        await _checkWholePage(t);
        semantics.dispose();
      });
    }
  }

  testWidgets('telefono stretto, testo 200%: i pop-up nuovi stanno nello schermo', (t) async {
    final semantics = t.ensureSemantics();
    await pumpCharacterApp(t, _repo(), initial: '/characters/a', size: const Size(320, 5000), textScale: 2);
    await openSheetMenu(t, 'character-edit');
    await _checkPage(t);
    await t.tapAt(const Offset(4, 4));
    await t.pumpAndSettle();
    await openSheetTab(t, 'borsa');
    await t.tap(find.byKey(const Key('bag-coins')));
    await t.pumpAndSettle();
    for (final open in [ // in ordine dall'alto in basso
      const Key('purse-exchange'),
      const Key('inventory-row-tor0000001'),
      const Key('inventory-add'),
    ]) {
      final scrollable = find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first;
      await t.scrollUntilVisible(find.byKey(open), 300, scrollable: scrollable);
      await t.pumpAndSettle();
      await t.tap(find.byKey(open));
      await t.pumpAndSettle();
      await _checkPage(t);
      await t.tapAt(const Offset(4, 4)); // tocco fuori: si chiude
      await t.pumpAndSettle();
    }
    semantics.dispose();
  });
}
