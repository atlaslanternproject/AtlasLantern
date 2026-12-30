// SCHEDA — la linguetta Magia a schermo (30/12/2026): i dati della bozza si vedono dopo salvataggio
// e rilettura, la carta si apre, filtri e viste, chi non lancia incantesimi, voci non visibili;
// 320 e 390 px, testo al 200%, tema chiaro e computer senza niente fuori dai bordi.
// Se fallisce: lib/features/characters/presentation/sheet/spells/.
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_viewer.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import '../page_harness.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;
const _tall = Size(390, 3000);
Finder _spell(String id) => find.byKey(Key('sheet-spell-$id'));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(find.byKey(Key(key)));
  await t.pumpAndSettle();
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  testWidgets('Warlock dalla creazione: trucchetti e preparati si vedono, la carta si apre, "Perché?"', (t) async {
    final d = readyDraft('CLS012');
    await pumpSheet(t, savedFrom(d, _srd), size: _tall, tab: 'magia');
    for (final id in d.prepared) {
      expect(_spell(id), findsOneWidget);
    }
    expect(_spell(d.cantrips.first), findsNothing, reason: 'riga chiusa');
    await _tap(t, 'spell-group-cantrip');
    for (final id in d.cantrips) {
      expect(_spell(id), findsOneWidget);
    }
    expect(find.text('Slot incantesimo, Magia del patto'), findsOneWidget);
    expect(find.textContaining('riposo breve o lungo'), findsOneWidget);
    expect(find.byKey(const Key('spell-view-book')), findsNothing, reason: 'non ha un libro');
    await _tap(t, 'sheet-dc-AST006');
    expect(find.byKey(const Key('sheet-why-dc')), findsOneWidget);
    expect(find.textContaining('Base di ogni CD', findRichText: true), findsWidgets);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await _tap(t, 'sheet-spell-${d.prepared.first}');
    expect(find.byType(EntryViewer), findsOneWidget);
  });

  testWidgets('Mago: libro, viste e "Cosa vuol dire?"', (t) async {
    final d = readyDraft('CLS007');
    await pumpSheet(t, savedFrom(d, _srd), size: _tall, tab: 'magia');
    await _tap(t, 'spell-group-book');
    for (final id in d.book) {
      expect(_spell(id), findsOneWidget, reason: id);
    }
    await _tap(t, 'spell-view-book');
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(d.book.toSet().difference(d.prepared.toSet()).length));
    expect(_spell(d.cantrips.first), findsNothing);
    await _tap(t, 'spell-view-all');
    expect(_spell(d.cantrips.first), findsOneWidget);
    await _tap(t, 'spell-meaning-open');
    expect(find.byKey(const Key('spell-meaning')), findsOneWidget);
    expect(find.textContaining('Nelle regole 2024'), findsOneWidget);
  });

  testWidgets('il filtro della provenienza mostra solo quelli e si toglie', (t) async {
    const c = Character(id: 'a', base: CharacterBase(name: 'Prova', build: CharacterBuild(
      species: SpeciesPick('SPC009', option: 'infernal', spellAbility: 'AST006'),
      classes: [ClassPick('CLS003', level: 5, subclass: 'SCL003')],
      spells: SpellPicks(cantrips: ['CAN020'], prepared: ['SPL041']),
    )));
    await pumpSheet(t, c, size: _tall, tab: 'magia');
    expect(_spell('SPL041'), findsOneWidget);
    await _tap(t, 'spell-origin-specie');
    expect(_spell('SPL041'), findsNothing);
    expect(_spell('SPL097'), findsOneWidget);
    await _tap(t, 'spell-origin-specie');
    expect(_spell('SPL041'), findsOneWidget);
  });

  testWidgets('Guerriero, modulo breve e voci non visibili: una frase chiara, mai un buco', (t) async {
    const fighter = Character(id: 'a', base: CharacterBase(name: 'Prova', build: CharacterBuild(classes: [ClassPick('CLS005')])));
    await pumpSheet(t, fighter, tab: 'magia');
    expect(find.byKey(const Key('spells-none')), findsOneWidget);
    await pumpSheet(t, const Character(id: 'a', base: CharacterBase(name: 'Bram')), tab: 'magia');
    expect(find.byKey(const Key('spells-no-class')), findsOneWidget);
    const gone = Character(id: 'a', base: CharacterBase(name: 'Prova', build: CharacterBuild(classes: [ClassPick('CLS900')], spells: SpellPicks(prepared: ['SPL900', 'SPL041']))));
    await pumpSheet(t, gone, size: _tall, tab: 'magia');
    expect(find.byKey(const Key('spells-class-gone')), findsOneWidget);
    expect(find.text('Incantesimo non disponibile'), findsOneWidget);
    expect(_spell('SPL041'), findsOneWidget);
    // Nel gruppo: la classe e l'incantesimo privati (finti) si vedono come gli altri.
    await pumpSheet(t, gone, size: _tall, tab: 'magia', member: true);
    expect(find.byKey(const Key('spells-class-gone')), findsNothing);
    expect(find.text('Incantesimo non disponibile'), findsNothing);
  });

  for (final (size, text) in [(const Size(320, 700), 1.0), (const Size(390, 844), 1.0), (const Size(320, 700), 2.0), (const Size(390, 844), 2.0), (const Size(768, 1024), 1.0), (const Size(1440, 900), 1.0)]) {
    for (final theme in [ThemeMode.dark, ThemeMode.light]) {
      testWidgets('${size.width.toInt()} px, testo ${text.toInt()}, ${theme.name}: niente fuori dai bordi', (t) async {
        final c = savedFrom(readyDraft('CLS007', name: 'Aurelia della Torre Spezzata'), _srd);
        await pumpSheet(t, c, size: size, text: text, theme: theme);
        expect(t.takeException(), isNull);
        for (final tab in ['magia', 'borsa', 'scheda']) {
          await openSheetTab(t, tab);
          expect(t.takeException(), isNull, reason: tab);
          final list = t.state<ScrollableState>(find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first).position;
          while (list.pixels < list.maxScrollExtent) {
            list.jumpTo((list.pixels + 400).clamp(0, list.maxScrollExtent));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull, reason: tab);
          }
          list.jumpTo(0);
          await t.pumpAndSettle();
        }
      });
    }
  }
}
