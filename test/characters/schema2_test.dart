// Schema 2 del personaggio (26/12/2026, docs/decisioni/SCHEMA-PERSONAGGIO-2.md):
// passaggio dallo schema 1 solo in memoria, scrittura di schema e base insieme alla prima
// modifica, andata e ritorno di un personaggio di 20° livello con tutte le scelte,
// lettura tollerante e limiti. Se fallisce: character_codec.dart, character_build_codec.dart,
// character_changes.dart o character_build_check.dart.
import 'dart:convert';

import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_undo.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:atlaslantern_flutter/features/characters/domain/purse_actions.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// Documento schema 1 come lo scrive oggi l'app pubblicata (v0.97 e prima).
Map<String, Object?> _schema1() => {
      'schema': 1,
      'base': {'name': 'Brunilde', 'strength': 17, 'size': 'small'},
      'play': {
        'countCoinWeight': true,
        'purse': {'MON004': 25, 'MON003': 3},
        'items': {
          'abcdefghij': {'ref': 'OBJ090', 'refVersion': 1, 'quantity': 20},
          'klmnopqrst': {'ref': 'OBJ004', 'refVersion': 1, 'quantity': 1, 'containerId': 'abcdefghij'},
        },
      },
    };

/// Personaggio di 20° livello con tutte le scelte (anche le più lunghe).
Character level20() => Character(
      id: 'l20',
      base: CharacterBase(
        name: 'Lucien',
        size: CreatureSize.medium,
        abilities: const {Ast.str: 10, Ast.dex: 14, Ast.con: 14, Ast.int_: 14, Ast.wis: 14, Ast.cha: 18},
        build: CharacterBuild(
          abilityMethod: 'standard',
          species: const SpeciesPick('SPC009', option: 'abyssal', spellAbility: 'AST006'),
          background: const BackgroundPick('BCK001', increase: {'AST005': 2, 'AST006': 1}),
          languages: const ['LNG001', 'LNG003', 'LNG010'],
          classes: [
            ClassPick('CLS012',
                level: 20,
                subclass: 'SCL012',
                skills: const ['ABL003', 'ABL007'],
                hp: [8, ...List.filled(19, 5)],
                choices: {
                  'eldritchInvocations_1': [for (var i = 0; i < 10; i++) 'invocation$i'],
                  for (final l in [11, 13, 15, 17]) 'mysticArcanum_${l}_spell_${(l - 11) ~/ 2 + 6}': const ['SPL300'],
                }),
          ],
          feats: [
            const FeatPick('TLN048', source: FeatSource.background, choices: {'spellList': ['wizard'], 'cantrips': ['CAN005', 'CAN020']}),
            for (final l in [4, 8, 12, 16])
              FeatPick('TLN009', source: FeatSource.classFeature, level: l, choices: const {'abilities': ['AST006', 'AST006']}),
            const FeatPick('TLN031', source: FeatSource.classFeature, level: 19),
          ],
          spells: const SpellPicks(cantrips: ['CAN010', 'CAN033'], prepared: ['SPL001', 'SPL002']),
          classEquipment: 'a',
          backgroundEquipment: 'b',
          overrides: const [BaseOverride('classes.0.hp.3', 7, base: 5)],
        ),
      ),
    );

void main() {
  test('schema 1: convertito solo in memoria; Forza, taglia, nome, borsa e inventario identici', () {
    final c = decodeCharacter('b1', _schema1());
    expect(c.storedSchema, 1);
    expect(c.base.strength, 17);
    expect(c.base.abilities, {Ast.str: 17, Ast.dex: 10, Ast.con: 10, Ast.int_: 10, Ast.wis: 10, Ast.cha: 10});
    expect((c.base.name, c.base.size), ('Brunilde', CreatureSize.small));
    final play = encodeCharacter(c)['play'];
    expect(jsonEncode(play), jsonEncode(encodePlay(decodeCharacter('b1', _schema1()).play)));
    expect(play, {
      'countCoinWeight': true,
      'purse': {'MON004': 25, 'MON003': 3},
      'items': (_schema1()['play']! as Map)['items'],
    });
    expect(isNewerSchema(_schema1()), isFalse);
  });

  test('prima modifica di uno schema 1: schema e base scritti INSIEME, play solo i campi cambiati', () {
    final before = decodeCharacter('b1', _schema1());
    final after = addCoins(before, Coin.gp, 5);
    final fields = changedFields(before, after);
    expect(fields.keys.toSet(), {'schema', 'base', 'play.purse.MON004'});
    expect(fields['schema'], 2);
    expect(fields['base'], {
      'name': 'Brunilde',
      'size': 'small',
      'abilities': {'AST001': 17, 'AST002': 10, 'AST003': 10, 'AST004': 10, 'AST005': 10, 'AST006': 10},
    });
    expect(fields['play.purse.MON004'], const FieldIncrement(5));
    // Come lo applica Firestore: niente più "strength", tutto il resto identico.
    final doc = applyFields(_schema1(), fields);
    expect((doc['base']! as Map).containsKey('strength'), isFalse);
    final back = decodeCharacter('b1', doc);
    expect((back.storedSchema, back.base.strength, back.play.coins(Coin.gp)), (2, 17, 30));
    expect(jsonEncode(encodePlay(back.play)), jsonEncode(encodePlay(after.play)));
    // Nessuna modifica: non si scrive niente (il passaggio non parte da solo).
    expect(changedFields(before, before), isEmpty);
  });

  test('dopo il passaggio: solo i campi cambiati, come prima', () {
    final c = decodeCharacter('b1', applyFields(_schema1(), {'schema': 2, 'base': encodeBase(decodeCharacter('b1', _schema1()).base)}));
    expect(c.storedSchema, 2);
    expect(changedFields(c, c.copyWith(base: c.base.copyWith(abilities: {Ast.wis: 15}))), {'base.abilities.AST005': 15});
    expect(changedFields(c, c.copyWith(base: c.base.copyWith(strength: 18))), {'base.abilities.AST001': 18});
  });

  test('20° livello con tutte le scelte: andata e ritorno identici, valido', () {
    final c = level20();
    final json = jsonDecode(jsonEncode(encodeCharacter(c))) as Map<String, Object?>;
    final back = decodeCharacter('l20', json);
    expect(jsonEncode(encodeCharacter(back)), jsonEncode(encodeCharacter(c)));
    expect(back.base.build.level, 20);
    expect(back.base.build.feats.where((f) => f.id == 'TLN009').map((f) => f.level), [4, 8, 12, 16]);
    expect(validateCharacter(c), isEmpty);
    expect(jsonEncode(json).length, lessThan(15000));
  });

  test('lettura tollerante: campi rovinati saltati, liste tagliate al massimo', () {
    final c = decodeCharacter('x', {
      'schema': 2,
      'base': {
        'name': 'X',
        'size': 'medium',
        'abilities': {'AST001': 31, 'AST002': 'sedici', 'AST006': 12},
        'abilityMethod': 'dadi magici',
        'species': {'id': 'UNCODICETROPPOLUNGO'},
        'background': {'id': 'BCK001', 'increase': {'AST001': 3, 'AST002': 1}},
        'languages': [for (var i = 0; i < 15; i++) 'LNG00$i'],
        'classes': [
          {'id': 'CLS001', 'level': 99, 'hp': [12, 0, 'x', 7]},
          {'id': 'CLS002', 'level': 1},
        ],
        'feats': ['non è una mappa', {'level': 4}],
      },
    });
    expect(c.base.abilities[Ast.str], 10);
    expect(c.base.abilities[Ast.dex], 10);
    expect(c.base.abilities[Ast.cha], 12);
    final b = c.base.build;
    expect((b.abilityMethod, b.species), (null, null));
    expect(b.background!.increase, {'AST002': 1});
    expect(b.languages, hasLength(10));
    expect(b.classes.single.level, 20);
    expect(b.classes.single.hp, [12, 7]);
    expect(b.feats, isEmpty);
    expect(isNewerSchema(const {'schema': 3}), isTrue);
    expect(isNewerSchema(const {'schema': 2}), isFalse);
  });

  test('limiti: troppi talenti o un punteggio fuori da 1–30 → non si salva', () {
    final c = level20();
    final many = c.copyWith(
      base: CharacterBase(
        name: c.base.name,
        abilities: c.base.abilities,
        build: CharacterBuild(feats: [for (var i = 0; i < 31; i++) const FeatPick('TLN001')]),
      ),
    );
    expect(validateCharacter(many), contains('build'));
    expect(validateCharacter(c.copyWith(base: c.base.copyWith(abilities: {Ast.dex: 0}))), contains('abilities'));
  });
}
