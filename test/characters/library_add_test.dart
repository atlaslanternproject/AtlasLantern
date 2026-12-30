// AGGIUNGI AL PERSONAGGIO dalla Biblioteca (31/12/2026): dove va una voce, gli avvisi, "ce l'ha già",
// Annulla e Togli dalla scheda. Solo voci SRD e voci finte.
// Se fallisce: domain/library_add.dart o presentation/add/.
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_viewer_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/library_add.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_spells.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../creation/creation_helpers.dart';
import '../creation/ready_drafts.dart';
import 'page_harness.dart';
import 'sheet/sheet_helpers.dart';

late CreationCatalog _srd;

Character _ready(String cls, {String id = 'a'}) => savedFrom(readyDraft(cls), _srd, id: id);
CompendiumEntry _e(String id) => _srd.byId[id]!;

/// Primo incantesimo di [level] che è (o non è) nella lista [list] e che [c] non ha.
CompendiumEntry _spell(Character c, int level, String list, {bool on = true}) => _srd.ofType('spell').firstWhere((e) =>
    CreationCatalog.spellLevel(e) == level &&
    (e.data['classes'] as List).contains(list) == on &&
    !sheetSpells(c.base, _srd).all.any((s) => s.id == e.id));

List<String> _codes(Character c, CompendiumEntry e, AddPlace p) => [for (final w in addWarnings(c.base, e, p, _srd)) w.code];
Character _saved(FakeCharacterRepository r, [String id = 'a']) => decodeCharacter(id, r.docs[id]!);
Widget _card(CompendiumEntry e) => Scaffold(body: Center(child: SingleChildScrollView(child: EntryViewerActions(entry: e))));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(find.byKey(Key(key)));
  await t.pumpAndSettle();
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  test('quali voci si possono aggiungere: incantesimi e talenti senza scelte', () {
    expect(_srd.ofType('spell').every(canAddToCharacter), isTrue);
    final feats = {for (final e in _srd.ofType('feat')) if (canAddToCharacter(e)) e.slug};
    expect(feats, {'feat.savage_attacker', 'feat.alert', 'feat.great_weapon_fighting', 'feat.two_weapon_fighting', 'feat.defense', 'feat.archery'});
    for (final type in ['class', 'species', 'background', 'rule', 'monster']) {
      expect(_srd.byId.values.where((e) => e.type == type).any(canAddToCharacter), isFalse, reason: type);
    }
  });

  test('dove: trucchetti, preparati, e per il Mago anche il libro', () {
    final wizard = _ready('CLS007'), warlock = _ready('CLS012');
    expect(addPlaces(wizard.base, _spell(wizard, 0, 'wizard'), _srd), [AddPlace.cantrips]);
    expect(addPlaces(wizard.base, _spell(wizard, 1, 'wizard'), _srd), [AddPlace.book, AddPlace.prepared]);
    expect(addPlaces(warlock.base, _spell(warlock, 1, 'warlock'), _srd), [AddPlace.prepared]);
  });

  test('avvisi: fuori lista, livello troppo alto, oltre il numero, non nel libro, senza magia, senza classe', () {
    final w = _ready('CLS007');
    expect(_codes(w, _spell(w, 1, 'wizard'), AddPlace.book), isEmpty);
    expect(_codes(w, _spell(w, 1, 'wizard'), AddPlace.prepared), ['over', 'notInBook']);
    expect(_codes(w, _spell(w, 3, 'wizard'), AddPlace.book), ['tooHigh']);
    expect(_codes(w, _spell(w, 1, 'wizard', on: false), AddPlace.book), ['offList']);
    expect(_codes(w, _spell(w, 0, 'wizard'), AddPlace.cantrips), ['over']);
    expect(_codes(_ready('CLS005'), _spell(w, 1, 'wizard'), AddPlace.prepared), ['noMagic']);
    const none = Character(id: 'n', base: CharacterBase(name: 'Senza'));
    expect(_codes(none, _spell(none, 1, 'wizard'), AddPlace.prepared), ['noClass']);
    // Stile di combattimento: il Mago non ha il privilegio, il Guerriero sì.
    expect(_codes(w, _e('TLN028'), AddPlace.feat), ['prerequisite']);
    expect(_codes(_ready('CLS005'), _e('TLN028'), AddPlace.feat), isEmpty);
  });

  test('aggiungere cambia una lista sola, si rilegge uguale, e si toglie', () {
    final c = _ready('CLS012'), s = _spell(c, 1, 'warlock', on: false);
    final after = addFromLibrary(c, s, AddPlace.prepared);
    expect(after.base.build.spells.prepared, [...c.base.build.spells.prepared, s.id]);
    expect(after.base.build.spells.cantrips, c.base.build.spells.cantrips);
    final read = decodeCharacter('a', encodeCharacter(after));
    expect(alreadyThere(read.base, s, AddPlace.prepared, _srd), isTrue);
    expect(sheetSpells(read.base, _srd).all.firstWhere((x) => x.id == s.id).sources.single.origin, SpellOrigin.aggiunto);
    expect(encodeCharacter(removeSpell(read, s.id)), encodeCharacter(c));
    // Ciò che dà la specie o la sottoclasse non si toglie.
    final given = sheetSpells(c.base, _srd).of(SpellState.always).where((x) => !c.base.build.spells.prepared.contains(x.id));
    for (final x in given) {
      expect(removablePlace(c.base, x.id), isNull);
    }
  });

  test('oltre i posti che si possono salvare: errore, non un personaggio rovinato', () {
    var c = _ready('CLS012');
    final all = _srd.spells(1).followedBy(_srd.spells(2)).followedBy(_srd.spells(3)).where((x) => !c.base.build.spells.prepared.contains(x)).toList();
    expect(() {
      for (final id in all) {
        c = addFromLibrary(c, _e(id), AddPlace.prepared);
      }
    }, throwsStateError);
    expect(c.base.build.spells.prepared, hasLength(40));
  });

  testWidgets('due personaggi: si sceglie, avvisa, aggiunge lo stesso, Annulla', (t) async {
    final a = _ready('CLS012'), b = _ready('CLS005', id: 'b');
    final repo = FakeCharacterRepository()..seed(a)..seed(b);
    final s = _spell(a, 3, 'warlock', on: false);
    final data = await t.runAsync(loadCompendium);
    await pumpCharacterApp(t, repo, home: _card(s), size: const Size(390, 1200), compendium: data);
    await _tap(t, 'viewer-add');
    await _tap(t, 'add-character-b');
    expect(find.textContaining('non lancia incantesimi'), findsOneWidget);
    await _tap(t, 'add-character-a');
    expect(find.textContaining('Non è nella lista'), findsOneWidget);
    expect(find.textContaining('È di 3º livello'), findsOneWidget);
    expect(find.text('Aggiungi lo stesso'), findsOneWidget);
    await _tap(t, 'add-confirm');
    expect(_saved(repo).base.build.spells.prepared, contains(s.id));
    expect(find.textContaining('fra i preparati'), findsOneWidget);
    await _tap(t, 'done-undo');
    expect(encodeCharacter(_saved(repo)), encodeCharacter(a));
    expect(encodeCharacter(_saved(repo, 'b')), encodeCharacter(b));
  });

  testWidgets('se c\'è già lo dice e non si aggiunge', (t) async {
    final a = _ready('CLS012');
    final repo = FakeCharacterRepository()..seed(a);
    final data = await t.runAsync(loadCompendium);
    await pumpCharacterApp(t, repo, home: _card(_e(a.base.build.spells.cantrips.first)), size: const Size(390, 1200), compendium: data);
    await _tap(t, 'viewer-add');
    expect(find.byKey(const Key('add-already')), findsOneWidget);
    await _tap(t, 'add-confirm');
    expect(repo.writes, 0);
  });

  testWidgets('regole e classi: il pulsante non c\'è', (t) async {
    final data = await t.runAsync(loadCompendium);
    await pumpCharacterApp(t, FakeCharacterRepository(), home: _card(_e('CLS012')), compendium: data);
    expect(find.byKey(const Key('viewer-add')), findsNothing);
    expect(find.byKey(const Key('viewer-favorite')), findsOneWidget);
  });

  testWidgets('scheda: Togli dai preparati con Annulla; il talento aggiunto si toglie', (t) async {
    final base = _ready('CLS012');
    final a = addFromLibrary(base, _e('TLN005'), AddPlace.feat);
    final repo = await pumpSheet(t, a, tab: 'magia', size: const Size(390, 1400));
    final id = a.base.build.spells.prepared.first;
    await _tap(t, 'sheet-spell-$id');
    await _tap(t, 'viewer-remove');
    expect(_saved(repo).base.build.spells.prepared, isNot(contains(id)));
    await _tap(t, 'done-undo');
    expect(_saved(repo).base.build.spells.prepared, a.base.build.spells.prepared);
    expect(find.text('Annullato.'), findsOneWidget);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await openSheetTab(t, 'privilegi');
    final row = find.byKey(Key('feat-${a.base.build.feats.length - 1}-TLN005'));
    await t.ensureVisible(row);
    await t.pumpAndSettle();
    await t.tap(row);
    await t.pumpAndSettle();
    await _tap(t, 'feat-remove');
    expect(encodeCharacter(_saved(repo)), encodeCharacter(base));
    await _tap(t, 'done-undo');
    expect(_saved(repo).base.build.feats.last.id, 'TLN005');
  });
}
