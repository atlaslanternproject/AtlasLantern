// Stato di gioco: le scritture VERE dell'app, un'azione dopo l'altra (31/12/2026). Per 12 classi ai
// livelli 5 e 20 (e uno in schema 1) registra ciò che partirebbe verso il server (danni, cure, slot, usi, Dadi Vita,
// condizioni, morte, riposi, Annulla, due dispositivi) e controlla che il risultato sia quello atteso.
// Le stesse scritture finiscono in build/app_writes.json: test/firestore_rules/app_writes.test.mjs le
// manda all'emulatore con le regole del server. Se fallisce: domain/state/, character_changes.dart.
import 'dart:convert';
import 'dart:io';

import 'package:atlaslantern_flutter/features/characters/data/character_saver.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_undo.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/cast_ways.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/sheet_state.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/state_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/state_rest.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_spells.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../sheet/sheet_helpers.dart';

Object? _wire(Object? v) => switch (v) {
      FieldIncrement(:final by) => {r'$inc': by},
      FieldDelete() => {r'$del': true},
      _ => v,
    };

void main() {
  test('le scritture dell\'app, dalla prima all\'ultima', () async {
    final cat = await srdCatalog(), out = <Map<String, Object?>>[];
    for (final cls in cat.byId.values.where((e) => e.type == 'class')) {
      // 0 = personaggio di prima della creazione guidata, ancora in schema 1.
      for (final level in [if (cls.id == 'CLS012') 0, 5, 20]) {
        final id = '${cls.id}_$level';
        final start = Character(
          id: id,
          storedSchema: level == 0 ? 1 : characterSchema,
          base: CharacterBase(
            name: 'Prova $id',
            abilities: const {Ast.str: 14, Ast.dex: 14, Ast.con: 14, Ast.int_: 16, Ast.wis: 16, Ast.cha: 16},
            build: level == 0 ? const CharacterBuild() : CharacterBuild(classes: [ClassPick(cls.id, level: level, hp: [8, for (var i = 1; i < level; i++) 5])], spells: const SpellPicks(prepared: ['SPL001', 'SPL002'])),
          ),
        );
        final steps = <Map<String, Object?>>[];
        final first = level == 0 ? {...encodeCharacter(start), 'schema': 1, 'base': {'name': start.base.name, 'strength': 14, 'size': 'medium'}} : encodeCharacter(start);
        var server = first, c = decodeCharacter(id, first), label = '';
        final saver = CharacterSaver(
          report: (i) => fail('$id $label: ${i.reason}'),
          write: (_, fields) async {
            server = applyFields(server, fields);
            steps.add({'step': label, 'fields': {for (final e in fields.entries) e.key: _wire(e.value)}});
          },
        );
        Future<void> go(String name, Character Function(Character c, SheetState v) act) async {
          label = name;
          final before = c, after = act(c, sheetState(c, cat));
          await saver.save(before, after);
          c = decodeCharacter(id, server);
          expect(encodeState(c.play.state), encodeState(after.play.state), reason: '$id $name');
        }

        await go('danni', (c, v) => takeDamage(c, v, 9).character);
        await go('temporanei', (c, v) => setTemp(c, 6));
        await go('danni con i temporanei', (c, v) => takeDamage(c, v, 10).character);
        final hurt = c;
        await go('cura', (c, v) => heal(c, v, 5));
        // Annulla l'ultima azione.
        label = 'annulla';
        await saver.send(c, hurt, undoPlan(before: hurt, after: c, current: c).fields);
        c = decodeCharacter(id, server);
        expect(encodeState(c.play.state), encodeState(hurt.play.state), reason: '$id annulla');
        for (final g in sheetState(c, cat).slots) {
          await go('slot ${g.key}', (c, v) => setSlotsLeft(c, g, 0));
        }
        for (final u in sheetState(c, cat).uses) {
          await go('uso ${u.key}', (c, v) => setUsesLeft(c, u.key, u.max, 0));
        }
        await go('riposo breve', (c, v) => restPlan(c, cat, (id) => cat.byId[id], long: false).after);
        for (final d in sheetState(c, cat).hitDice) {
          await go('Dado Vita', (c, v) => spendHitDie(c, v, d, rolled: 4, conMod: 2));
        }
        for (final s in sheetSpells(c.base, cat).all.take(3)) {
          final way = castWays(c, cat, sheetState(c, cat), s).firstOrNull;
          if (way != null) await go('lancio ${s.id}', (c, v) => castSpell(c, s, way));
        }
        await go('concentrazione', (c, v) => concentrateOn(c, 'SPL088'));
        await go('condizione', (c, v) => addCondition(c, 'CND005', duration: '1 minuto'));
        await go('altra condizione', (c, v) => addCondition(c, 'CND012'));
        await go('tolta', (c, v) => removeCondition(c, 'CND005'));
        await go('affaticamento', (c, v) => setExhaustion(c, 3));
        await go('ispirazione', (c, v) => setInspiration(c, true));
        await go('a terra', (c, v) => takeDamage(c, v, 200).character);
        await go('tiro contro la morte', (c, v) => setDeathSaves(c, const DeathSaves(successes: 2, failures: 1)));
        await go('rialzato', (c, v) => heal(c, v, 1));
        await go('riposo lungo', (c, v) => restPlan(c, cat, (id) => cat.byId[id], long: true).after);
        // Due dispositivi senza rete, partiti dallo stesso personaggio.
        final same = c;
        for (final n in [3, 4]) {
          label = 'dispositivo $n';
          await saver.send(same, same, changedFields(same, takeDamage(same, sheetState(same, cat), n).character));
        }
        c = decodeCharacter(id, server);
        expect(c.play.state.damage, level == 0 ? 0 : 7, reason: id); // senza classe i PF non si conoscono
        out.add({'id': id, 'start': first, 'steps': steps, 'end': server});
      }
    }
    expect(out.length, 25);
    File('build/app_writes.json')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(out));
  });
}
