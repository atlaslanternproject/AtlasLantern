// Suppliche e talenti SRD negli attacchi (31/12/2026). Se fallisce: domain/sheet/battle_traits.dart.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/battle_traits.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_attacks.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sheet_helpers.dart';

late CreationCatalog _srd;
late Map<String, SpellAction> _actions;

Character _hero(String cls, int level, {Map<String, List<String>> choices = const {}, List<FeatPick> feats = const [], List<String> cantrips = const [], List<String> items = const []}) => Character(
      id: 'a',
      base: CharacterBase(
        name: 'Prova',
        abilities: const {Ast.str: 14, Ast.dex: 12, Ast.con: 12, Ast.int_: 10, Ast.wis: 10, Ast.cha: 18},
        build: CharacterBuild(classes: [ClassPick(cls, level: level, choices: choices)], feats: feats, spells: SpellPicks(cantrips: cantrips)),
      ),
      play: PlayState(items: {
        for (final (i, key) in items.indexed) 'item00000$i': InventoryItem(entry: EntryInstance(ref: _srd.byId.values.firstWhere((e) => e.name['en'] == key && e.type == 'weapon').id, refVersion: 1)),
      }),
    );

SheetAttack _at(Character c, String id) => sheetAttacks(c, _srd, _actions).firstWhere((a) => a.id == id);
List<String> _codes(SheetAttack a) => [for (final e in a.extras) e.code];
int _value(SheetAttack a, String code) => a.extras.firstWhere((e) => e.code == code).value;
Map<String, List<String>> _inv(List<String> codes, [Map<String, List<String>> more = const {}]) => {'eldritchInvocations_1': codes, ...more};

void main() {
  setUpAll(() async {
    _srd = await srdCatalog();
    _actions = {for (final e in _srd.byId.values) if (e.type == spellActionType) ...{for (final a in [?SpellAction.fromData(e.data)]) a.spell: a}};
  });

  test('un trucchetto adatto solo: Carisma ai danni, gittata e spinta', () {
    final c = _hero('CLS012', 5, choices: _inv(['agonizingBlast', 'eldritchSpear', 'repellingBlast']), cantrips: ['CAN006']);
    final a = _at(c, 'CAN006');
    expect(('${a.damage}', a.times, a.extraRange), ('1d10 + 4', 2, 150));
    expect(_codes(a), ['agonizingBlast', 'eldritchSpear', 'repellingBlast']);
  });

  test('due trucchetti: prima niente, poi quello scelto; respingente solo con tiro per colpire', () {
    var c = _hero('CLS012', 5, choices: _inv(['agonizingBlast', 'repellingBlast']), cantrips: ['CAN006', 'CAN022', 'CAN003']);
    expect(('${_at(c, 'CAN006').damage}', '${_at(c, 'CAN022').damage}'), ('1d10', '2d8'));
    final b = battleTraits(c, _srd).bindings;
    expect(b.first.from, ['CAN006', 'CAN022', 'CAN003']);
    expect(b.first.picks, isEmpty);
    expect(b.last.from, ['CAN006', 'CAN022']);
    c = setBinding(c, b.first, ['CAN022']);
    expect(decodeCharacter('a', encodeCharacter(c)).base.build.classes.single.choices['agonizingBlast_1_cantrip'], ['CAN022']);
    expect(('${_at(c, 'CAN006').damage}', '${_at(c, 'CAN022').damage}'), ('1d10', '2d8 + 4'));
    c = setBinding(c, battleTraits(c, _srd).bindings.first, []);
    expect(c.base.build.classes.single.choices.keys, ['eldritchInvocations_1']);
  });

  test('Patto della lama: solo l\'arma scelta usa il Carisma, con competenza e più attacchi', () {
    var c = _hero('CLS012', 12, choices: _inv(['pactOfTheBlade', 'thirstingBlade', 'devouringBlade', 'eldritchSmite', 'lifedrinker']), items: ['Greatsword', 'Longbow']);
    expect((_at(c, 'item000000').hit!.value, _at(c, 'item000000').attacks), (2, 1));
    final blade = battleTraits(c, _srd).bindings.single;
    expect(blade.from, ['item000000'], reason: 'solo in mischia');
    c = setBinding(c, blade, ['item000000']);
    final a = _at(c, 'item000000');
    expect((a.hit!.value, '${a.damage}', a.attacks), (8, '2d6 + 4', 3));
    expect(_codes(a), ['pactOfTheBlade', 'eldritchSmite', 'lifedrinker']);
    expect(_value(a, 'eldritchSmite'), 6); // slot di 5º: 1d8 + 5d8
    expect(_at(c, 'item000001').attacks, 1);
  });

  test('Attacco extra per livello; a due mani 1 e 2 valgono 3', () {
    final c = _hero('CLS005', 11, feats: const [FeatPick('TLN017'), FeatPick('TLN004')], items: ['Greatsword', 'Longsword', 'Longbow', 'Dagger']);
    final great = _at(c, 'item000000'), long = _at(c, 'item000001');
    expect((great.attacks, great.damage.die(1), great.damage.die(2), great.damage.die(5)), (3, 3, 3, 5));
    expect((long.damage.die(1), long.twoHands!.die(1), _at(c, 'item000002').damage.die(1)), (1, 3, 1));
    expect(_codes(great), ['damageDieMinimum', 'rollWeaponDamageTwice']);
    expect(_codes(_at(c, 'item000003')), ['lightNoModifier', 'rollWeaponDamageTwice']);
    expect(_at(_hero('CLS005', 4, items: ['Greatsword']), 'item000000').attacks, 1);
    expect(_at(_hero('CLS005', 20), 'unarmed').attacks, 4);
  });

  test('due armi e doni epici', () {
    final c = _hero('CLS005', 19, feats: const [FeatPick('TLN018'), FeatPick('TLN034', choices: {'abilities': ['AST001']})], items: ['Dagger']);
    final a = _at(c, 'item000000');
    expect(_codes(a), ['lightExtraAttackModifier', 'overwhelmingStrike']);
    expect(_value(a, 'overwhelmingStrike'), 15); // Forza 14 + 1 del dono
  });

  for (final size in const [Size(320, 640), Size(1440, 900)]) {
    testWidgets('${size.width.toInt()} px: la scheda mostra la supplica e fa scegliere il trucchetto', (t) async {
      final c = _hero('CLS012', 5, choices: _inv(['agonizingBlast']), cantrips: ['CAN006', 'CAN022']);
      final repo = await pumpSheet(t, c, size: size);
      Future<void> tap(String k) async {
        await t.ensureVisible(find.byKey(Key(k)));
        await t.pumpAndSettle();
        await t.tap(find.byKey(Key(k)));
        await t.pumpAndSettle();
      }

      await tap('sheet-mode-battle');
      expect(find.text('Deflagrazione agonizzante: scegli'), findsOneWidget);
      await tap('attack-binding-agonizingBlast');
      await tap('attack-bind-CAN006');
      expect(find.text('Deflagrazione agonizzante'), findsOneWidget);
      expect(repo.docs['a'].toString(), contains('agonizingBlast_1_cantrip: [CAN006]'));
      expect(t.takeException(), isNull);
    });
  }
}
