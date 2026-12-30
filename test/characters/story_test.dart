// Aspetto, carattere e storia (30/12/2026): campo base.story. Si scrive solo se c'è qualcosa, si
// rilegge uguale, non si perde cambiando il nome o l'inventario, e i limiti sono gli stessi delle
// regole Firestore. Se fallisce: character_story.dart, character_codec.dart, firestore.rules.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_story.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'character_helpers.dart';
import 'page_harness.dart';

const _story = {'age': '24 anni', 'backstory': 'Parole di prova.', 'alignment': 'NG'};
Character _hero(Map<String, String> story) => Character(id: 'c1', base: CharacterBase(name: 'Prova', story: story));

void main() {
  test('andata e ritorno; senza testi il campo non si scrive', () {
    final doc = jsonDecode(jsonEncode(encodeCharacter(_hero(_story)))) as Map<String, Object?>;
    expect(((doc['base']! as Map)['story'] as Map).length, storyLimits.length + 1, reason: 'le regole contano 14 campi');
    expect(decodeCharacter('c1', doc).base.story, _story);
    expect((encodeCharacter(_hero(const {}))['base']! as Map).containsKey('story'), isFalse);
    expect(encodeStory(const {'age': ''}), isNull);
  });

  test('cambiare nome o inventario non perde i testi', () {
    final before = _hero(_story);
    final after = before.copyWith(base: before.base.copyWith(name: 'Nuovo'));
    final doc = applyChanges(encodeCharacter(before), changedFields(before, after));
    expect(decodeCharacter('c1', doc).base.name, 'Nuovo');
    expect(decodeCharacter('c1', doc).base.story, _story);
  });

  test('limiti: al massimo sì, uno in più no; campo sconosciuto e allineamento inventato no', () {
    for (final MapEntry(:key, :value) in storyLimits.entries) {
      expect(storyProblems({key: 'a' * value}), isEmpty, reason: key);
      expect(validateCharacter(_hero({key: 'a' * (value + 1)})), contains(problemStory), reason: key);
    }
    expect(storyProblems(const {'altro': 'x'}), isNotEmpty);
    expect(storyProblems(const {'alignment': 'XX'}), isNotEmpty);
    expect(alignmentCodes.every((c) => storyProblems({'alignment': c}).isEmpty), isTrue);
  });

  test('lettura tollerante: campi rovinati saltati, testo troppo lungo fermato', () {
    final s = decodeStory({'age': 3, 'altro': 'x', 'alignment': 'XX', 'eyes': 'b' * 90, 'hair': ''});
    expect(s, {'eyes': 'b' * 40});
    expect(decodeStory('x'), isEmpty);
  });

  test('lo stesso limite totale sta nelle regole Firestore', () {
    final total = storyLimits.values.reduce((a, b) => a + b);
    expect(File('firestore.rules').readAsStringSync(), contains('$total'));
  });

  test("l'esportazione dei dati contiene i testi", () async {
    final repo = FakeCharacterRepository()..seed(_hero(_story));
    final out = jsonEncode(await repo.exportAll('u1'));
    expect(out, contains('Parole di prova.'));
  });
}
