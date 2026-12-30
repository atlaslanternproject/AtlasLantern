// SCHEDA — linguette Privilegi, Storia e Borsa (30/12/2026): privilegi con le scelte fatte, testi
// ritagliati dalla Biblioteca, storia che si salva da sola senza toccare altro, borsa a riquadri e
// valore degli oggetti, personaggio del modulo breve, tutti i formati senza niente fuori dai bordi.
// Se fallisce: lib/features/characters/presentation/sheet/{features,story,bag}/.
import 'package:atlaslantern_flutter/compendium/domain/class_text.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/compendium/domain/trait_text.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_value.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_features.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/sheet/story/story_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import '../page_harness.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;
Finder _k(String key) => find.byKey(Key(key));
const _old = Character(id: 'a', base: CharacterBase(name: 'Bram'));

InventoryItem _item(String ref, {int q = 1, String? box}) => InventoryItem(entry: EntryInstance(ref: ref, refVersion: 1), quantity: q, containerId: box);

Character _warlock() => _old.copyWith(
      base: _old.base.copyWith(
        story: {'personality': 'Parlo poco.', 'alignment': 'CG'},
        build: const CharacterBuild(
          species: SpeciesPick('SPC009', option: 'abyssal', spellAbility: 'AST006'),
          background: BackgroundPick('BCK001', increase: {'AST006': 2, 'AST005': 1}),
          classes: [ClassPick('CLS012', level: 5, subclass: 'SCL012', hp: [8, 5, 5, 5, 5], choices: {'eldritchInvocations_1': ['agonizingBlast']})],
          feats: [FeatPick('TLN048', source: FeatSource.background, choices: {'spellList': ['cleric'], 'cantrips': ['CAN016']})],
        ),
      ),
      play: PlayState(purse: const {Coin.gp: 10}, items: {'bag0000001': _item('OBJ094'), 'tent000001': _item('OBJ089', box: 'bag0000001'), 'arrow00001': _item('ARM001')}),
    );

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  test('ogni privilegio di classe e sottoclasse e ogni tratto ha il suo testo, IT e EN', () {
    final missing = <String>[];
    for (final e in _srd.byId.values.where((e) => e.type == 'class' || e.type == 'subclass')) {
      for (final lang in ['it', 'en']) {
        final text = splitClassText(e.textIn(lang)!);
        for (final f in e.data['features'] as List) {
          if (f['code'] == 'subclassFeature') continue;
          if (featureSection(text, f['name'][lang] as String, f['level'] as int) == null) missing.add('$lang ${e.id} ${f['code']} ${f['level']}');
        }
      }
    }
    expect(missing, isEmpty);
    // Un privilegio di un altro nome non prende il paragrafo sbagliato.
    final fighter = splitClassText(_srd.byId['CLS005']!.textIn('it')!);
    expect(featureSection(fighter, 'Azione impetuosa (due utilizzi)', 17)!.title, 'Azione impetuosa');
    expect(featureSection(fighter, 'Inesistente', 2), isNull);
    expect(traitText('**Uno.** a\n\nb\n\n**Due.** c', 'uno'), 'a\n\nb');
    expect(traitText('**Uno.** a', 'Tre'), '');
  });

  test('gruppi: classe senza righe segnaposto, sottoclasse fino al livello, scelte sulla riga giusta', () {
    final groups = sheetFeatureGroups(_warlock().base, _srd);
    expect(groups.map((g) => g.entryId), ['CLS012', 'SCL012']);
    expect(groups.first.features.any((f) => f.feature.code == 'subclassFeature'), isFalse);
    expect(groups.expand((g) => g.features).every((f) => f.feature.level <= 5), isTrue);
    expect(groups.first.features.expand((f) => f.choices).expand((c) => c.picks), contains('agonizingBlast'));
    expect(sheetFeatureGroups(_old.base, _srd), isEmpty);
  });

  test('valore: prezzo per pezzi; oggetti personali e voci mancanti contano 0', () {
    final c = _warlock();
    expect(itemsValueCp(c, (id) => _srd.byId[id]), 200 + 500 + (_srd.byId['OBJ089']!.data['priceCp'] as int));
    expect(itemsValueCp(c, (_) => null), 0);
  });

  test('storia: salva dopo la pausa solo i campi scritti e non perde ciò che arriva intanto', () {
    final saved = <(Character, Character)>[];
    final d = StoryDraft(_warlock(), (a, b) => saved.add((a, b)));
    d.write('ideals', 'Libertà ');
    // Arriva una modifica da un altro dispositivo.
    d.sync(_warlock().copyWith(base: _warlock().base.copyWith(story: {'personality': 'Nuovo', 'alignment': 'CG'})));
    expect(d.texts['ideals'], 'Libertà ');
    expect(d.texts['personality'], 'Nuovo');
    d.flush();
    d.flush();
    expect(saved, hasLength(1));
    expect(saved.single.$2.base.story, {'personality': 'Nuovo', 'alignment': 'CG', 'ideals': 'Libertà'});
  });

  testWidgets('Privilegi: scelte in vista, il testo si apre', (t) async {
    await pumpSheet(t, _warlock(), size: const Size(390, 6000), tab: 'privilegi');
    expect(_k('features-incomplete'), findsNothing);
    final row = find.byWidgetPredicate((w) => '${w.key}'.contains('feature-CLS012-eldritchInvocations'));
    expect(row, findsWidgets);
    await t.tap(row.first);
    await t.pumpAndSettle();
    expect(find.textContaining('Scelto: '), findsOneWidget);
    expect(_k('feat-0-TLN048'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => '${w.key}'.contains('trait-')), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('Storia: si scrive e si salva da sola, anche cambiando linguetta', (t) async {
    final repo = await pumpSheet(t, _warlock(), size: const Size(390, 3000), tab: 'storia');
    Map<String, String> story() => decodeCharacter('a', repo.docs['a']!).base.story;
    final before = repo.writes;
    await t.enterText(find.descendant(of: _k('sheet-story-bonds'), matching: find.byType(TextField)), 'La maestra');
    await t.pump(const Duration(milliseconds: 500));
    expect(repo.writes, before);
    await t.pump(storyTypingPause);
    await t.pumpAndSettle();
    expect(repo.writes, before + 1);
    expect(story(), {'personality': 'Parlo poco.', 'alignment': 'CG', 'bonds': 'La maestra'});
    await t.enterText(find.descendant(of: _k('sheet-story-flaws'), matching: find.byType(TextField)), 'Curioso');
    await openSheetTab(t, 'scheda');
    expect(story()['flaws'], 'Curioso');
    expect(decodeCharacter('a', repo.docs['a']!).base.build.classes.single.level, 5);
  });

  testWidgets('Borsa: riquadri, filtri, contenitore che si chiude, due modi per aggiungere', (t) async {
    await pumpSheet(t, _warlock(), size: const Size(390, 2400), tab: 'borsa');
    expect(_k('purse-total'), findsNothing);
    await t.tap(_k('bag-coins'));
    await t.pumpAndSettle();
    expect(_k('purse-total'), findsOneWidget);
    await t.tap(_k('inventory-fold-bag0000001'));
    await t.pumpAndSettle();
    expect(_k('inventory-row-tent000001'), findsNothing);
    await t.tap(_k('bag-filter-person'));
    await t.pumpAndSettle();
    expect(_k('inventory-row-arrow00001'), findsOneWidget);
    expect(_k('inventory-row-bag0000001'), findsNothing);
    await t.tap(_k('bag-filter-consumables'));
    await t.pumpAndSettle();
    expect(find.text('Nessun oggetto qui.'), findsOneWidget);
    await t.tap(_k('inventory-add'));
    await t.pumpAndSettle();
    expect(_k('inventory-add-library'), findsOneWidget);
    expect(_k('inventory-add-personal'), findsOneWidget);
  });

  for (final (size, text) in [(const Size(320, 700), 1.0), (const Size(320, 700), 2.0), (const Size(390, 844), 2.0), (const Size(768, 1024), 1.0), (const Size(1440, 900), 1.0), (const Size(1100, 700), 2.0)]) {
    testWidgets('${size.width.toInt()} px, testo ${text.toInt()}, chiaro Warlock: le tre linguette, anche dal modulo breve', (t) async {
      for (final c in [_warlock(), savedFrom(readyDraft('CLS007'), _srd), _old]) {
        await pumpSheet(t, c, size: size, text: text, theme: ThemeMode.light, style: 'warlock');
        for (final tab in ['privilegi', 'storia', 'borsa']) {
          await openSheetTab(t, tab);
          expect(t.takeException(), isNull, reason: '$tab ${c.base.name}');
        }
        for (final tile in ['bag-coins', 'bag-load', 'bag-value']) {
          await t.ensureVisible(_k(tile));
          await t.pumpAndSettle();
          await t.tap(_k(tile));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: tile);
        }
      }
    });
  }
}
