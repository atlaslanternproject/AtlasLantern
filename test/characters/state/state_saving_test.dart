// Stato di gioco: come si salva (31/12/2026). Campo per campo, come differenza, anche la prima volta;
// due dispositivi senza rete si sommano; personaggio in schema 1 = due scritture in ordine.
// Se fallisce: character_changes.dart, character_codec.dart, character_saver.dart.
import 'dart:async';

import 'package:atlaslantern_flutter/features/characters/data/character_saver.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_undo.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:flutter_test/flutter_test.dart';

const _start = Character(id: 'a', base: CharacterBase(name: 'Prova'));

Character _merge(Character start, List<Character> devices) {
  var server = encodeCharacter(start);
  for (final d in devices) {
    server = applyFields(server, changedFields(start, d));
  }
  return decodeCharacter('a', server);
}

void main() {
  const full = GameState(damage: 12, temp: 4, slots: {'1': 2, 'pact': 1}, hitDice: {'CLS012': 3}, uses: {'rage': 1}, inspiration: true,
      conditions: {'CND005': '1 minuto', 'CND012': ''}, exhaustion: 2, concentration: 'SPL088', deathOk: 1, deathFail: 2);

  test('andata e ritorno; riposato = nessun campo in più (stessi documenti di oggi)', () {
    final json = encodeCharacter(_start.withState(full));
    expect(encodeState(decodeCharacter('a', json).play.state), encodeState(full));
    expect((encodeCharacter(_start)['play']! as Map).containsKey('state'), isFalse);
    expect(encodeState(decodeState({'damage': 'x', 'slots': 3, 'conditions': ['CND005'], 'exhaustion': 99, 'deathOk': 7})), {'exhaustion': 6, 'deathOk': 3});
  });

  test('primo colpo: solo quel campo, come differenza, mai "state" intero', () {
    expect(changedFields(_start, _start.withState(const GameState(damage: 7))), {'play.state.damage': const FieldIncrement(7)});
    final fields = changedFields(_start, _start.withState(full));
    expect(fields.keys.where((k) => const {'play.state', 'play.state.slots', 'play.state.uses', 'play.state.conditions'}.contains(k)), isEmpty);
    expect(fields['play.state.slots.pact'], const FieldIncrement(1));
    expect(fields['play.state.conditions.CND005'], {'duration': '1 minuto'});
  });

  test('due dispositivi senza rete creano lo stato: danni sommati, slot e condizioni di tutti e due', () {
    final phone = _start.withState(const GameState(damage: 7, slots: {'pact': 1}, conditions: {'CND005': ''}));
    final pc = _start.withState(const GameState(damage: 5, slots: {'1': 1}, conditions: {'CND012': ''}, inspiration: true));
    final s = _merge(_start, [phone, pc]).play.state;
    expect((s.damage, s.inspiration), (12, true));
    expect(s.slots, {'pact': 1, '1': 1});
    expect(s.conditions.keys, unorderedEquals(['CND005', 'CND012']));
  });

  test('due cure insieme portano sotto zero: il numero resta grezzo e la modifica dopo è giusta', () {
    final hurt = _start.withState(const GameState(damage: 6));
    final merged = _merge(hurt, [_start, _start]);
    expect(merged.play.state.damage, -6);
    expect(changedFields(merged, merged.withState(const GameState(damage: 5))), {'play.state.damage': const FieldIncrement(11)});
  });

  test('Annulla toglie solo la propria azione', () {
    final after = _start.withState(const GameState(damage: 7, conditions: {'CND005': ''}));
    final now = after.withState(after.play.state.copyWith(damage: 10));
    final undone = applyToCharacter(now, undoPlan(before: _start, after: after, current: now).fields);
    expect(undone.play.state.damage, 3);
    expect(undone.play.state.conditions, isEmpty);
  });

  test('controlli prima di salvare', () {
    expect(validateCharacter(_start.withState(full)), isEmpty);
    for (final bad in [
      const GameState(damage: 1000), const GameState(slots: {'10': 1}), const GameState(uses: {'a.b': 1}),
      GameState(conditions: {'CND005': 'x' * 41}), GameState(uses: {for (var i = 0; i < 61; i++) 'u$i': 1}), //
    ]) {
      expect(validateCharacter(_start.withState(bad)), [problemState]);
    }
  });

  test('schema 1: prima il passaggio, poi lo stato, anche senza rete (tutte e due in coda, nell\'ordine)', () async {
    const old = Character(id: 'a', base: CharacterBase(name: 'Vecchio'), storedSchema: 1);
    final sent = <Map<String, Object?>>[], net = Completer<void>();
    final saver = CharacterSaver(
        write: (_, fields) {
          sent.add(fields);
          return net.future; // senza rete: Firestore non finisce finché non torna
        },
        report: (_) => fail('nessun avviso'));
    final done = saver.save(old, old.withState(const GameState(damage: 4)));
    await Future<void>.delayed(Duration.zero);
    expect(sent.length, 2);
    expect(sent.first.keys.toSet(), {'schema', 'base'});
    expect(sent.last, {'play.state.damage': const FieldIncrement(4)});
    net.complete();
    expect(await done, isTrue);
  });
}
