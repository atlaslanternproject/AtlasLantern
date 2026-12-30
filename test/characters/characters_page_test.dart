// F5.3 — la Taverna e la scheda: elenco vuoto con Lucien, "Nuovo personaggio" (nome
// obbligatorio, Forza 1–30, taglia), apertura della scheda, "Modifica", "Elimina" con
// Lucien serio, massimo 20, salvataggio rifiutato → avviso "Modifica non salvata",
// personaggio di una versione più nuova solo da guardare.
// Se fallisce: lib/features/characters/presentation/.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/data/save_issue_store.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_open_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'page_harness.dart';

Character _c(String id, String name, {int strength = 10}) =>
    Character(id: id, base: CharacterBase(name: name, strength: strength));

// Il modulo breve si apre da "Nuovo personaggio" solo con la creazione guidata spenta.
final _shortForm = [guidedCreationProvider.overrideWithValue(false)];

void main() {
  testWidgets('Taverna vuota: Lucien e "0 di 20 personaggi"', (t) async {
    await pumpCharacterApp(t, FakeCharacterRepository());
    expect(find.byKey(const Key('characters-empty')), findsOneWidget);
    expect(find.text('0 di 20 personaggi'), findsOneWidget);
  });

  testWidgets('Nuovo personaggio: nome obbligatorio, Forza e taglia, poi la scheda', (t) async {
    final repo = FakeCharacterRepository();
    await pumpCharacterApp(t, repo, overrides: _shortForm);
    await t.tap(find.byKey(const Key('character-new')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    expect(find.text('Scrivi un nome.'), findsOneWidget);
    expect(repo.docs, isEmpty);
    await t.enterText(find.byKey(const Key('character-name')), '  Lyra ');
    await t.tap(find.byTooltip('Aumenta la Forza'));
    await t.pump();
    await t.tap(find.byTooltip('Aumenta la Forza'));
    await t.pump();
    await t.tap(find.byKey(const Key('character-size-small')));
    await t.ensureVisible(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    final saved = decodeCharacter('char0', repo.docs['char0']!);
    expect(saved.base.name, 'Lyra');
    expect(saved.base.strength, 12);
    expect(saved.base.size, CreatureSize.small);
    // Si apre la scheda del personaggio nuovo.
    // Le 6 caratteristiche con il modificatore e la taglia (dal 30/12/2026 nella riga dei sensi).
    expect(find.byKey(const Key('character-abilities')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('sheet-ability-AST001')), matching: find.text('+1')), findsOneWidget); // Forza 12 (REG002)
    // Nato con il modulo breve: la scheda dice cosa manca, senza numeri inventati.
    expect(find.byKey(const Key('sheet-incomplete')), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('sheet-senses')));
    await t.pumpAndSettle();
    await t.tap(find.text('Sensi, lingue e resistenze'));
    await t.pumpAndSettle();
    expect(find.text('Taglia: Piccola'), findsOneWidget);
  });

  testWidgets('Forza scritta a mano: fuori da 1–30 non si conferma', (t) async {
    await pumpCharacterApp(t, FakeCharacterRepository(), overrides: _shortForm);
    await t.tap(find.byKey(const Key('character-new')));
    await t.pumpAndSettle();
    await t.tap(find.text('10'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('number-input')), '31');
    await t.tap(find.byKey(const Key('number-confirm')));
    await t.pumpAndSettle();
    expect(find.text('Scrivi un numero intero da 1 a 30.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('number-input')), '18');
    await t.tap(find.byKey(const Key('number-confirm')));
    await t.pumpAndSettle();
    expect(find.text('18'), findsOneWidget);
  });

  testWidgets('elenco in ordine di nome; tocco = scheda; Modifica salva solo il cambio', (t) async {
    final repo = FakeCharacterRepository()
      ..seed(_c('b', 'Zed'))
      ..seed(_c('a', 'Ária'));
    await pumpCharacterApp(t, repo);
    final names = t.widgetList<Text>(find.textContaining(RegExp(r'^(Zed|Ária)$'))).map((w) => w.data).toList();
    expect(names, ['Ária', 'Zed']);
    expect(find.text('2 di 20 personaggi'), findsOneWidget);
    await t.tap(find.text('Zed'));
    await t.pumpAndSettle();
    await openSheetMenu(t, 'character-edit');
    await t.enterText(find.byKey(const Key('character-name')), 'Zed il Grande');
    await t.ensureVisible(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    expect(decodeCharacter('b', repo.docs['b']!).base.name, 'Zed il Grande');
    expect(find.text('Zed il Grande'), findsWidgets); // titolo della scheda aggiornato
  });

  testWidgets('Elimina: Lucien serio, Annulla non tocca niente, Elimina toglie e torna indietro', (t) async {
    final repo = FakeCharacterRepository()..seed(_c('a', 'Bram'));
    await pumpCharacterApp(t, repo, initial: '/characters/a');
    await openSheetMenu(t, 'character-delete');
    expect(find.byKey(const Key('popup-lucien')), findsOneWidget);
    expect(find.text('Eliminare Bram?'), findsOneWidget);
    await t.tap(find.text('Annulla'));
    await t.pumpAndSettle();
    expect(repo.docs.containsKey('a'), isTrue);
    await openSheetMenu(t, 'character-delete');
    await t.tap(find.widgetWithText(ElevatedButton, 'Elimina'));
    await t.pumpAndSettle();
    expect(repo.docs, isEmpty);
    expect(find.byKey(const Key('characters-empty')), findsOneWidget);
  });

  testWidgets('massimo 20: il pulsante spiega perché e non apre il modulo', (t) async {
    final repo = FakeCharacterRepository();
    for (var i = 0; i < 20; i++) {
      repo.seed(_c('c$i', 'Eroe $i'));
    }
    await pumpCharacterApp(t, repo);
    await t.tap(find.byKey(const Key('character-new')));
    await t.pumpAndSettle();
    expect(find.textContaining('Hai già 20 personaggi'), findsOneWidget);
    expect(find.byKey(const Key('character-name')), findsNothing);
  });

  testWidgets('salvataggio rifiutato: avviso "Modifica non salvata", Riprova lo rimanda', (t) async {
    final repo = FakeCharacterRepository()..seed(_c('a', 'Bram'));
    final container = await pumpCharacterApp(t, repo, initial: '/characters/a');
    repo.failNext = 'permission-denied';
    await openSheetMenu(t, 'character-edit');
    await t.enterText(find.byKey(const Key('character-name')), 'Bram II');
    await t.ensureVisible(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    expect(find.text('Modifica non salvata'), findsOneWidget);
    expect(container.read(saveIssuesProvider), hasLength(1));
    await t.tap(find.text('Riprova'));
    await t.pumpAndSettle();
    expect(container.read(saveIssuesProvider), isEmpty);
    expect(decodeCharacter('a', repo.docs['a']!).base.name, 'Bram II');
  });

  testWidgets('creazione rifiutata: avviso, Riprova lo crea', (t) async {
    final repo = FakeCharacterRepository()..failNext = 'unavailable';
    final container = await pumpCharacterApp(t, repo, overrides: _shortForm);
    await t.tap(find.byKey(const Key('character-new')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('character-name')), 'Nuovo');
    await t.ensureVisible(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('character-form-save')));
    await t.pumpAndSettle();
    expect(find.text('Modifica non salvata'), findsOneWidget);
    expect(container.read(saveIssuesProvider).single.isNew, isTrue);
    await t.tap(find.text('Riprova'));
    await t.pumpAndSettle();
    expect(repo.docs.keys, ['char0']);
  });

  testWidgets('personaggio di una versione più nuova: si guarda, non si modifica', (t) async {
    final repo = FakeCharacterRepository();
    repo.docs['a'] = {...encodeCharacter(_c('a', 'Futuro')), 'schema': 99};
    await pumpCharacterApp(t, repo, initial: '/characters/a');
    expect(find.textContaining('versione più nuova'), findsOneWidget);
    await t.tap(find.byKey(const Key('character-menu')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('character-delete')), findsOneWidget);
    expect(find.byKey(const Key('character-edit')), findsNothing);
  });

  testWidgets('personaggio eliminato altrove: la scheda lo dice', (t) async {
    await pumpCharacterApp(t, FakeCharacterRepository(), initial: '/characters/sparito');
    expect(find.textContaining('non c\'è più'), findsOneWidget);
  });
}
