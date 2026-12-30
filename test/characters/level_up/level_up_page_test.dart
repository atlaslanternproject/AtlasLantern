// SALI DI LIVELLO — le pagine (30/12/2026): la freccia della scheda, i quattro passi, il dado, la
// conferma, "Annulla la salita", i casi in cui non si può, e la misura su telefono piccolo con il
// testo grande. Se fallisce: lib/features/characters/presentation/level_up/.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_result.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_view.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import '../page_harness.dart';
import '../sheet/sheet_helpers.dart';
import 'level_helpers.dart';

late CreationCatalog _srd;

Character _at(String cls, int level) {
  var c = savedFrom(readyDraft(cls), _srd);
  while (c.base.build.level < level) {
    c = c.copyWith(base: levelUp(c.base, _srd));
  }
  return c;
}

Future<void> _tap(WidgetTester t, Key key) async {
  await t.ensureVisible(find.byKey(key).first);
  await t.pumpAndSettle();
  await t.tap(find.byKey(key).first);
  await t.pumpAndSettle();
}

Future<void> _next(WidgetTester t) => _tap(t, const Key('creation-next'));
Future<FakeCharacterRepository> _open(WidgetTester t, Character c, {Size size = const Size(390, 844), double text = 1, ThemeMode theme = ThemeMode.dark}) async {
  final repo = await pumpSheet(t, c, size: size, text: text, theme: theme);
  await _tap(t, const Key('character-level-up'));
  return repo;
}

bool _enabled(WidgetTester t) => t.widget<FilledButton>(find.byKey(const Key('creation-next'))).onPressed != null;
CharacterBuild _saved(FakeCharacterRepository r) => decodeCharacter('a', r.docs['a']!).base.build;

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  testWidgets('Guerriero dal 1º al 2º: quattro passi, conferma, salvato, annulla', (t) async {
    final c = _at('CLS005', 1);
    final repo = await _open(t, c);
    expect(find.text('Guerriero 2'), findsOneWidget);
    await _next(t);
    expect(find.byKey(const Key('level-hp-gain')), findsOneWidget);
    await _next(t);
    expect(find.text('Nuovi privilegi'), findsOneWidget);
    for (final m in complete(levelView(c.base, _srd)).choices) {
      expect(m.id, isNotEmpty);
    }
    await _next(t);
    expect(find.byKey(const Key('level-table')), findsOneWidget);
    expect(_saved(repo).level, 1, reason: 'prima della conferma non cambia niente');
    await _next(t);
    expect(find.text('Livello 2'), findsOneWidget);
    expect(_saved(repo).level, 2);
    await _tap(t, const Key('level-undo'));
    expect(_saved(repo).level, 1);
    expect(_saved(repo).classes.single.hp, c.base.build.classes.single.hp);
  });

  testWidgets('Dado Vita: si tira una volta, il risultato si salva', (t) async {
    final repo = await _open(t, _at('CLS005', 1));
    await _next(t);
    await _tap(t, const Key('level-hp-roll'));
    expect(_enabled(t), isFalse);
    await _tap(t, const Key('level-hp-die'));
    // Torre > Gameplay parte in Manuale: si scrive il dado vero.
    await t.enterText(find.byType(TextField).last, '9');
    await t.tap(find.text('Conferma').last);
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('level-hp-die')), findsNothing);
    expect(_enabled(t), isTrue);
    await _next(t);
    await _next(t);
    await _next(t);
    expect(_saved(repo).classes.single.hp.last, 9);
  });

  testWidgets('Warlock dal 5º al 6º: incantesimo nuovo e una sostituzione', (t) async {
    final c = _at('CLS012', 5);
    final repo = await _open(t, c);
    await _next(t);
    await _next(t);
    expect(_enabled(t), isFalse);
    expect(find.byKey(const Key('level-missing')), findsOneWidget);
    final v = levelView(c.base, _srd);
    final fresh = v.freeOf(v.choice('prepared')!);
    await _tap(t, const Key('creation-prepared-all'));
    await _tap(t, Key('creation-prepared-${fresh.first}'));
    expect(_enabled(t), isTrue);
    final gone = c.base.build.spells.prepared.first;
    await _tap(t, const Key('level-swap-prepared'));
    await _tap(t, Key('level-out-prepared-$gone'));
    expect(_enabled(t), isFalse, reason: 'manca cosa prendere al suo posto');
    await _tap(t, const Key('creation-pick-in.prepared-all'));
    await _tap(t, Key('creation-pick-in.prepared-${fresh[1]}'));
    await _next(t);
    await _next(t);
    final now = _saved(repo).spells.prepared;
    expect(now, containsAll([fresh[0], fresh[1]]));
    expect(now, isNot(contains(gone)));
  });

  testWidgets('4º livello: talento e +1 a due caratteristiche', (t) async {
    final repo = await _open(t, _at('CLS005', 3));
    await _next(t);
    await _next(t);
    await _tap(t, const Key('creation-pick-feat-TLN009'));
    await _tap(t, const Key('level-increase-1'));
    await _tap(t, const Key('level-ability-AST001'));
    expect(_enabled(t), isFalse);
    await _tap(t, const Key('level-ability-AST003'));
    // Una maestria nelle armi in più, se la classe la dà a questo livello.
    final v = levelView(decodeCharacter('a', repo.docs['a']!).base, _srd);
    for (final c in v.choices.where((c) => c.id.startsWith('class.'))) {
      final free = v.freeOf(c).first;
      await _tap(t, Key('creation-pick-${c.id}-$free'));
    }
    await _next(t);
    await _next(t);
    expect(_saved(repo).feats.last.choices['abilities'], ['AST001', 'AST003']);
  });

  testWidgets('la freccia non c\'è al 20º, senza classe o con due classi', (t) async {
    final top = _at('CLS005', 20);
    final two = top.copyWith(base: top.base.copyWith(build: const CharacterBuild(classes: [ClassPick('CLS005', level: 1), ClassPick('CLS007', level: 1)])));
    final none = top.copyWith(base: top.base.copyWith(build: const CharacterBuild()));
    expect(levelUpBlock(two, _srd, editable: true), 'many');
    expect(levelUpBlock(top, _srd, editable: false), 'readonly');
    for (final c in [top, none]) {
      await pumpSheet(t, c);
      expect(find.byKey(const Key('character-level-up')), findsNothing, reason: '${c.base.build.classes.map((x) => x.level)}');
      expect(find.byKey(const Key('character-menu')), findsOneWidget);
    }
  });

  for (final (name, size, text) in [('320 px, testo al 200%', const Size(320, 640), 2.0), ('390 px', const Size(390, 844), 1.0), ('computer', const Size(1440, 900), 1.0)]) {
    testWidgets('tutti i passi senza errori: $name', (t) async {
      for (final (cls, level) in [('CLS007', 2), ('CLS012', 3)]) {
        final c = _at(cls, level);
        await _open(t, c, size: size, text: text, theme: cls == 'CLS007' ? ThemeMode.light : ThemeMode.dark);
        expect(t.takeException(), isNull);
        await _next(t);
        await _next(t);
        await t.fling(find.byType(SingleChildScrollView).last, const Offset(0, -900), 2000);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(result(complete(levelView(c.base, _srd))).build.level, level + 1);
      }
    });
  }
}
