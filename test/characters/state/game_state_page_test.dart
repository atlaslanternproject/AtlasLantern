// Stato di gioco nella scheda (31/12/2026), con l'interruttore acceso solo qui: danni, a terra,
// concentrazione, slot, Lancia, usi, condizioni, riposi, pozione e "Annulla"; spento = scheda di prima.
// Se fallisce: lib/features/characters/presentation/sheet/state/. Solo voci SRD.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/providers/game_state_provider.dart';
import 'package:atlaslantern_flutter/features/characters/providers/portrait_providers.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../sheet/sheet_helpers.dart';

Finder _k(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(_k(key));
  await t.pumpAndSettle();
  await t.tap(_k(key));
  await t.pumpAndSettle();
}

Future<void> _pad(WidgetTester t, String digits) async {
  for (final d in digits.split('')) {
    await _tap(t, 'pad-$d');
  }
  await _tap(t, 'pad-confirm');
}

/// Dado vero (modo Manuale, quello di partenza): si scrive il risultato.
Future<void> _die(WidgetTester t, int value) async {
  await t.enterText(find.byType(TextField).last, '$value');
  await t.pump();
  await t.tap(find.descendant(of: find.byType(Dialog).last, matching: find.byType(ElevatedButton)).last);
  await t.pumpAndSettle();
  // Storico dei tiri e traguardi si scrivono uno dopo l'altro.
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
  }
}

/// Warlock 5 abissale: 38 PF, 2 slot del patto; Chiaroveggenza e Individuazione dei pensieri.
Character _warlock([GameState state = const GameState()]) => Character(
      id: 'a',
      base: const CharacterBase(
        name: 'Prova',
        abilities: {Ast.str: 10, Ast.dex: 14, Ast.con: 14, Ast.int_: 10, Ast.wis: 12, Ast.cha: 16},
        build: CharacterBuild(
          species: SpeciesPick('SPC009', option: 'abyssal'),
          classes: [ClassPick('CLS012', level: 5, subclass: 'SCL012', hp: [8, 5, 5, 5, 5])],
          spells: SpellPicks(cantrips: ['CAN006'], prepared: ['SPL088']),
        ),
      ),
      play: PlayState(state: state, items: const {
        'potion0000': InventoryItem(entry: EntryInstance(ref: 'OBJ072', refVersion: 1), quantity: 2),
        'rations000': InventoryItem(entry: EntryInstance(ref: 'OBJ075', refVersion: 1), quantity: 3),
      }),
    );

void main() {
  Future<GameState Function()> open(WidgetTester t, Character c, {String? tab, Size size = const Size(390, 844), double text = 1, bool on = true}) async {
    final repo = await pumpSheet(t, c, tab: tab, size: size, text: text, overrides: [gameStateProvider.overrideWithValue(on), portraitsEnabledProvider.overrideWithValue(false)]);
    return () => decodeCharacter('a', repo.docs['a']!).play.state;
  }

  testWidgets('spento: niente − e +, niente "Usa" né "Lancia"', (t) async {
    await open(t, _warlock(), on: false);
    expect(_k('hp-less'), findsNothing);
    expect(_k('play-inspiration'), findsNothing);
    expect(_k('sheet-number-hp'), findsOneWidget);
  });

  testWidgets('danni con resistenza, concentrazione che finisce, Annulla', (t) async {
    final state = await open(t, _warlock(const GameState(concentration: 'SPL088')));
    await _tap(t, 'hp-less');
    for (final d in ['pad-1', 'pad-2', 'pad-type-DMG009']) {
      await _tap(t, d); // veleno: resistenza del Tiefling abissale
    }
    expect(_k('pad-resisted'), findsOneWidget);
    expect(_k('pad-warning'), findsOneWidget);
    await _tap(t, 'pad-confirm');
    expect(state().damage, 6);
    await t.tap(find.widgetWithText(ElevatedButton, 'Tira').last);
    await t.pumpAndSettle();
    await _die(t, 3); // 3 + 2 = 5 contro CD 10
    expect(find.text('Concentrazione persa'), findsOneWidget);
    expect(state().concentration, isEmpty);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await _tap(t, 'hp-less');
    await _pad(t, '10');
    expect(state().damage, 16);
    await _tap(t, 'play-undo');
    expect(state().damage, 6);
    expect(_k('play-undo'), findsNothing);
  });

  testWidgets('a terra: tiri contro la morte, 20 naturale rialza', (t) async {
    final state = await open(t, _warlock(const GameState(damage: 30, temp: 2)));
    await _tap(t, 'hp-less');
    await _pad(t, '12');
    expect(find.text('Prova è a terra'), findsWidgets);
    expect((state().damage, state().temp), (38, 0));
    await _tap(t, 'death-roll');
    await _die(t, 9);
    expect(state().deathFail, 1);
    await _tap(t, 'death-roll');
    await _die(t, 20);
    expect(find.text('20 naturale! Torni a 1 punto ferita.'), findsOneWidget);
    expect((state().damage, state().deathFail), (37, 0));
  });

  testWidgets('cure e temporanei; ispirazione', (t) async {
    final state = await open(t, _warlock(const GameState(damage: 10, temp: 5)));
    await _tap(t, 'hp-more');
    await _pad(t, '4');
    await _tap(t, 'temp-more');
    await _pad(t, '3'); // più basso: resta 5
    expect((state().damage, state().temp), (6, 5));
    await _tap(t, 'temp-less');
    await _pad(t, '5');
    await _tap(t, 'play-inspiration');
    expect((state().temp, state().inspiration), (0, true));
  });

  testWidgets('Battaglia: slot corretti a mano, condizioni con durata, Indebolimento', (t) async {
    final state = await open(t, _warlock());
    await _tap(t, 'sheet-mode-battle');
    await _tap(t, 'play-slot-pact');
    await t.tap(find.byTooltip('Uno in meno'));
    await t.pumpAndSettle();
    await _tap(t, 'count-confirm');
    expect(state().slots, {'pact': 1});
    await _tap(t, 'play-condition-add');
    await _tap(t, 'condition-CND005');
    await t.enterText(find.descendant(of: _k('condition-duration'), matching: find.byType(TextField)), '1 minuto');
    await _tap(t, 'condition-apply');
    expect(state().conditions, {'CND005': '1 minuto'});
    expect(find.text('Svantaggio per le condizioni'), findsOneWidget);
    await _tap(t, 'play-condition-add');
    await _tap(t, 'condition-CND007');
    await _tap(t, 'condition-apply');
    await t.tap(find.byTooltip('Uno in più'));
    await t.pumpAndSettle();
    await _tap(t, 'count-confirm');
    expect(state().exhaustion, 1);
    await _tap(t, 'play-condition-end-CND005');
    expect(state().conditions, isEmpty);
  });

  testWidgets('Lancia: slot del patto, uso della specie, concentrazione che passa', (t) async {
    final state = await open(t, _warlock(const GameState(concentration: 'SPL001')), tab: 'magia');
    await _tap(t, 'sheet-spell-SPL088');
    await _tap(t, 'cast-open');
    expect(_k('cast-moves'), findsOneWidget);
    await _tap(t, 'cast-confirm');
    expect((state().slots['pact'], state().concentration), (1, 'SPL088'));
  });

  testWidgets('Privilegi: Usa Scaltrezza magica ridà metà degli slot', (t) async {
    final state = await open(t, _warlock(const GameState(slots: {'pact': 2})), tab: 'privilegi');
    await _tap(t, 'use-magicalCunning');
    expect(state().slots, {'pact': 1});
    expect(state().uses, {'magicalCunning': 1});
  });

  testWidgets('riposo breve con un Dado Vita, poi lungo con la razione', (t) async {
    final state = await open(t, _warlock(const GameState(damage: 20, slots: {'pact': 2}, uses: {'magicalCunning': 1})));
    await _tap(t, 'rest-short');
    await _tap(t, 'rest-die-CLS012');
    await _die(t, 6);
    expect((state().damage, state().hitDice['CLS012']), (12, 1));
    await _tap(t, 'rest-start');
    expect(state().slots, isEmpty);
    expect(state().uses, {'magicalCunning': 1});
    await _tap(t, 'rest-long');
    expect(_k('rest-row-hp'), findsOneWidget);
    await _tap(t, 'rest-ration');
    await _tap(t, 'rest-start');
    expect(encodeState(state()), isNull);
    await _tap(t, 'play-undo');
    expect(state().damage, 12);
  });

  testWidgets('pozione: i dadi si tirano e i punti ferita tornano; Annulla rimette tutto', (t) async {
    final state = await open(t, _warlock(const GameState(damage: 10)), tab: 'borsa');
    await _tap(t, 'inventory-row-potion0000');
    await _tap(t, 'item-use-consume');
    await _die(t, 5); // 5 + 2 = 7
    expect(find.textContaining('Prova recupera 7 punti ferita.'), findsOneWidget);
    expect(state().damage, 3);
    await _tap(t, 'item-undo');
    expect(state().damage, 10);
  });

  testWidgets('a 0 punti ferita non si riposa', (t) async {
    await open(t, _warlock(const GameState(damage: 38)));
    await _tap(t, 'rest-long');
    expect(_k('rest-down'), findsOneWidget);
    expect(t.widget<FilledButton>(_k('rest-start')).onPressed, isNull);
  });

  testWidgets('nessun testo tagliato: telefono piccolo, testo grande, computer', (t) async {
    const busy = GameState(damage: 38, conditions: {'CND005': '1 minuto'}, exhaustion: 2, concentration: 'SPL088', slots: {'pact': 1});
    for (final (size, text) in const [(Size(320, 640), 1.0), (Size(390, 844), 2.0), (Size(1440, 900), 1.0)]) {
      await open(t, _warlock(busy), size: size, text: text);
      await _tap(t, 'sheet-mode-battle');
      await _tap(t, 'play-death-open');
      await _tap(t, 'death-close');
      await _tap(t, 'play-condition-add');
      await _tap(t, 'condition-CND010');
      Navigator.of(t.element(_k('condition-apply'))).pop();
      await t.pumpAndSettle();
      await _tap(t, 'hp-less');
      await _tap(t, 'pad-types-all');
      Navigator.of(t.element(_k('pad-confirm'))).pop();
      await t.pumpAndSettle();
      await _tap(t, 'rest-long');
      expect(t.takeException(), isNull);
    }
  });
}
