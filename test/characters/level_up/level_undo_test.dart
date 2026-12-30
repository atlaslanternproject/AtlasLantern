// SALI DI LIVELLO — annullare l'ultima salita da Modifica (31/12/2026): per le 12 classi a ogni
// livello si torna esattamente com'era; ciò che è cambiato dopo resta; se la classe non è più quella,
// o la salita è di un altro dispositivo, non si fa. Solo voci SRD.
// Se fallisce: domain/level_up/level_up_undo.dart, data/last_level_store.dart, level_undo_section.dart.
import 'dart:convert';
import 'package:atlaslantern_flutter/features/characters/data/last_level_store.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_result.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_undo.dart';
import 'package:atlaslantern_flutter/features/characters/domain/library_add.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../creation/ready_drafts.dart';
import '../page_harness.dart';
import '../sheet/sheet_helpers.dart';
import 'level_helpers.dart';

late CreationCatalog _srd;

/// Come dal dispositivo: scritto e riletto.
LevelUndo _stored(Character before, Character after) => LevelUndo.fromJson(jsonDecode(jsonEncode(LevelUndo(before.base.build, after.base.build).toJson())))!;
Character _up(Character c) => c.copyWith(base: levelUp(c.base, _srd));

Character _at(String cls, int level) {
  var c = savedFrom(readyDraft(cls), _srd);
  while (c.base.build.level < level) {
    c = _up(c);
  }
  return c;
}

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(find.byKey(Key(key)).first);
  await t.pumpAndSettle();
  await t.tap(find.byKey(Key(key)).first);
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  test('12 classi, dal 2º al 20º: annullare riporta esattamente a prima', () {
    for (final r in readyCharacters()) {
      var c = savedFrom(readyDraft(r.id), _srd);
      for (var level = 2; level <= 20; level++) {
        final up = _up(c);
        final read = decodeCharacter('a', encodeCharacter(up));
        final back = withoutLastLevel(read, _stored(c, up));
        expect(back == null ? null : encodeCharacter(back), encodeCharacter(c), reason: '${r.id} $level');
        c = up;
      }
    }
  });

  test('una sostituzione torna indietro e ciò che è cambiato dopo resta', () {
    final c = _at('CLS012', 5), gone = c.base.build.spells.prepared.first;
    final v = complete(pick(levelView(c.base, _srd), 'out.prepared', [gone]));
    final up = c.copyWith(base: result(v));
    expect(up.base.build.spells.prepared, isNot(contains(gone)));
    final undo = _stored(c, up);
    // Dopo la salita: un incantesimo e un talento aggiunti, uno tolto, il nome e le monete cambiati.
    final extra = _srd.ofType('spell').firstWhere((e) => CreationCatalog.spellLevel(e) == 1 && !up.base.build.spells.prepared.contains(e.id) && !c.base.build.spells.prepared.contains(e.id));
    final kept = c.base.build.spells.prepared[1];
    var now = addFromLibrary(up, extra, AddPlace.prepared);
    now = addFromLibrary(now, _srd.byId['TLN005']!, AddPlace.feat);
    now = removeSpell(now, kept);
    now = now.copyWith(base: now.base.copyWith(name: 'Altro nome'));
    final back = withoutLastLevel(now, undo)!;
    expect(back.base.build.level, 5);
    expect(back.base.build.spells.prepared.toSet(), {...c.base.build.spells.prepared, extra.id}..remove(kept));
    expect(back.base.build.feats.last.id, 'TLN005');
    expect(back.base.build.feats, hasLength(c.base.build.feats.length + 1));
    expect(back.base.name, 'Altro nome');
  });

  test('non si fa: senza copia, dopo un\'altra salita, con dati rovinati', () {
    final c = _at('CLS005', 2), up = _up(c);
    expect(withoutLastLevel(up, null), isNull);
    expect(withoutLastLevel(_up(up), _stored(c, up)), isNull);
    expect(withoutLastLevel(c, _stored(c, up)), isNull);
    expect(LevelUndo.fromJson({'before': 1}), isNull);
    expect(LevelUndo.fromJson({'before': <String, Object?>{}, 'after': <String, Object?>{}}), isNull);
  });

  testWidgets('da Modifica: tabella, conferma, tornato al livello di prima', (t) async {
    final c = _at('CLS005', 1);
    final repo = await pumpSheet(t, c, size: const Size(390, 1200));
    await _tap(t, 'character-level-up');
    for (var i = 0; i < 4; i++) {
      await _tap(t, 'creation-next');
    }
    await _tap(t, 'level-sheet');
    expect(decodeCharacter('a', repo.docs['a']!).base.build.level, 2);
    expect((await SharedPreferences.getInstance()).getString(lastLevelStoreKey), isNotNull);
    await openSheetMenu(t, 'character-edit');
    await _tap(t, 'level-undo-last');
    expect(find.byKey(const Key('level-table')), findsOneWidget);
    expect(find.textContaining('Adesso', findRichText: true), findsWidgets);
    await _tap(t, 'level-undo-confirm');
    expect(find.textContaining('Salita annullata'), findsOneWidget);
    expect(repo.docs['a'], encodeCharacter(c));
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('character-name')), findsNothing, reason: 'Modifica si è chiusa');
  });

  testWidgets('su un altro dispositivo lo dice, al 1º livello non dice niente', (t) async {
    await pumpSheet(t, _at('CLS005', 2), size: const Size(390, 1200));
    await openSheetMenu(t, 'character-edit');
    expect(find.byKey(const Key('level-undo-not-here')), findsOneWidget);
    expect(find.byKey(const Key('level-undo-last')), findsNothing);
    await pumpSheet(t, _at('CLS005', 1), size: const Size(390, 1200));
    await openSheetMenu(t, 'character-edit');
    expect(find.byKey(const Key('level-undo-not-here')), findsNothing);
  });
}
