// Stato di gioco (31/12/2026): danni, cure, morte, concentrazione, slot, Dadi Vita, usi e riposi.
// Se fallisce: lib/features/characters/domain/state/ e lib/features/characters/domain/game_state.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/sheet_state.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/state_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/state/state_rest.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../sheet/sheet_helpers.dart';

void main() {
  late CreationCatalog cat;
  setUpAll(() async => cat = await srdCatalog());

  // Costituzione 14 (+2), Carisma 16 (+3), Saggezza 12 (+1).
  Character hero(String cls, int level, {String? subclass, SpeciesPick? species, List<FeatPick> feats = const [], Map<String, List<String>> choices = const {}}) => Character(
        id: 'a',
        base: CharacterBase(
          name: 'Prova',
          abilities: const {Ast.str: 10, Ast.dex: 14, Ast.con: 14, Ast.int_: 10, Ast.wis: 12, Ast.cha: 16},
          build: CharacterBuild(
            species: species,
            feats: feats,
            classes: [ClassPick(cls, level: level, subclass: subclass, hp: [8, for (var i = 1; i < level; i++) 5], choices: choices)],
          ),
        ),
      );
  SheetState view(Character c) => sheetState(c, cat);
  Character hurt(Character c, int n, {bool critical = false}) => takeDamage(c, view(c), n, critical: critical).character;
  Character rest(Character c, {required bool long}) => restPlan(c, cat, (id) => cat.byId[id], long: long).after;
  int uses(Character c, String key) => view(c).uses.singleWhere((u) => u.key == key).left;

  group('punti ferita', () {
    // Warlock 5: 8 + 4×5 + 5×2 = 38.
    late Character w;
    setUp(() => w = hero('CLS012', 5));

    test('i danni tolgono prima i temporanei, le cure non superano il massimo', () {
      expect((view(w).hp!.current, view(w).hp!.max), (38, 38));
      final c = hurt(setTemp(w, 5), 12);
      expect((view(c).hp!.current, view(c).hp!.temp, c.play.state.damage), (31, 0, 7));
      expect(view(heal(c, view(c), 50)).hp!.current, 38);
    });
    test('numeri fuori posto dal server: si leggono giusti e l\'azione dopo li aggiusta', () {
      final below = w.withState(const GameState(damage: -6));
      expect(view(below).hp!.current, 38);
      expect(hurt(below, 5).play.state.damage, 5);
      final over = w.withState(const GameState(damage: 60));
      expect(view(over).hp!.current, 0);
      expect(heal(over, view(over), 4).play.state.damage, 34);
    });
    test('a 0: è a terra, perde la concentrazione, i danni sono fallimenti (due se critico)', () {
      final r = takeDamage(concentrateOn(w, 'SPL088'), view(w), 40);
      expect((r.fell, r.concentrationLost, r.concentrationCheck, r.instantDeath), (true, true, null, false));
      expect(view(r.character).down, isTrue);
      final again = hurt(r.character, 3);
      expect(again.play.state.deathFail, 1);
      expect(view(hurt(again, 3, critical: true)).dead, isTrue);
      final up = heal(again, view(again), 1);
      expect((view(up).hp!.current, up.play.state.deathFail), (1, 0));
    });
    test('danno enorme: morte istantanea', () {
      final r = takeDamage(w, view(w), 76);
      expect((r.instantDeath, view(r.character).dead), (true, true));
      expect(takeDamage(w, view(w), 75).instantDeath, isFalse);
    });
    test('concentrazione: CD 10 o metà dei danni', () {
      final c = concentrateOn(w, 'SPL088');
      expect(takeDamage(c, view(c), 12).concentrationCheck, 10);
      expect(takeDamage(c, view(c), 30).concentrationCheck, 15);
      expect(takeDamage(w, view(w), 30).concentrationCheck, isNull);
      expect(addCondition(c, 'CND014').play.state.concentration, isEmpty); // Stordito
      expect(addCondition(c, 'CND005').play.state.concentration, 'SPL088'); // Avvelenato
    });
    test('tiri contro la morte: 20 rialza con 1 PF, 1 vale due fallimenti, tre successi = stabile', () {
      final c = hurt(w, 38);
      expect(view(rollDeathSave(c, view(c), 20).character).hp!.current, 1);
      expect(rollDeathSave(c, view(c), 1).character.play.state.deathFail, 2);
      var s = c;
      for (var i = 0; i < 3; i++) {
        s = rollDeathSave(s, view(s), 10).character;
      }
      expect(view(s).saves.state, DeathState.stable);
      expect(view(setExhaustion(w, 6)).dead, isTrue);
    });
  });

  group('slot, Dadi Vita e riposi', () {
    test('Warlock 5: due slot del patto, tornano con il riposo breve', () {
      var c = hero('CLS012', 5);
      final g = view(c).slots.single;
      expect((g.key, g.level, g.max, g.left), ('pact', 3, 2, 2));
      c = setSlotsLeft(c, g, 0);
      expect(c.play.state.slots, {'pact': 2});
      expect(rest(c, long: false).play.state.slots, isEmpty);
    });
    test('Mago 5: gli slot tornano solo con il lungo; gruppi per livello', () {
      var c = hero('CLS007', 5);
      expect([for (final g in view(c).slots) (g.key, g.max)], [('1', 4), ('2', 3), ('3', 2)]);
      c = setSlotsLeft(c, view(c).slots.first, 1);
      expect(rest(c, long: false).play.state.slots, {'1': 3});
      expect(rest(c, long: true).play.state.slots, isEmpty);
    });
    test('Dado Vita: dado + Costituzione, uno in meno; a 0 PF non si può', () {
      final c = hurt(hero('CLS012', 5), 20), d = view(c).hitDice.single;
      expect((d.die, d.max, d.left), (8, 5, 5));
      final after = spendHitDie(c, view(c), d, rolled: 6, conMod: 2);
      expect((view(after).hp!.current, view(after).hitDice.single.left), (26, 4));
      final down = hurt(c, 18);
      expect(identical(spendHitDie(down, view(down), d, rolled: 6, conMod: 2), down), isTrue);
    });
    test('riposo lungo: tutto pieno, un livello di Indebolimento in meno, le condizioni restano', () {
      var c = hurt(setTemp(hero('CLS012', 5), 3), 20);
      c = c.withState(c.play.state.copyWith(slots: {'pact': 1}, hitDice: {'CLS012': 3}, uses: {'magicalCunning': 1}, exhaustion: 2, conditions: {'CND005': '1 ora'}, concentration: 'SPL088'));
      final plan = restPlan(c, cat, (id) => cat.byId[id], long: true);
      expect((plan.hp, plan.slots.length, plan.hitDice.length, plan.uses.length, plan.exhaustion, plan.concentration), (true, 1, 1, 1, true, true));
      final s = plan.after.play.state;
      expect((s.damage, s.temp, s.slots.length, s.hitDice.length, s.uses.length, s.exhaustion), (0, 0, 0, 0, 0, 1));
      expect(s.conditions, {'CND005': '1 ora'});
    });
    test('il breve non tocca ciò che la scheda non conosce', () {
      final c = hero('CLS012', 5).withState(const GameState(uses: {'qualcosaDiPrivato': 1}));
      expect(rest(c, long: false).play.state.uses, {'qualcosaDiPrivato': 1});
    });
    test('Umano: ispirazione eroica dopo il lungo; Ranger 10: −1 Indebolimento anche con il breve', () {
      expect(rest(hero('CLS005', 1, species: const SpeciesPick('SPC010')), long: true).play.state.inspiration, isTrue);
      expect(rest(hero('CLS005', 1), long: true).play.state.inspiration, isFalse);
      expect(rest(setExhaustion(hero('CLS010', 10), 2), long: false).play.state.exhaustion, 1);
      expect(rest(setExhaustion(hero('CLS010', 9), 2), long: false).play.state.exhaustion, 2);
    });
  });

  group('usi limitati', () {
    test('Barbaro 5: 3 ire, il breve ne ridà una, il lungo tutte', () {
      var c = hero('CLS001', 5);
      expect(uses(c, 'rage'), 3);
      c = setUsesLeft(c, 'rage', 3, 0);
      expect(uses(rest(c, long: false), 'rage'), 1);
      expect(uses(rest(c, long: true), 'rage'), 3);
    });
    test('Bardo: Carisma; con il breve dal 5º livello', () {
      final four = setUsesLeft(hero('CLS002', 4), 'bardicInspiration', 3, 0), five = setUsesLeft(hero('CLS002', 5), 'bardicInspiration', 3, 0);
      expect((uses(rest(four, long: false), 'bardicInspiration'), uses(rest(five, long: false), 'bardicInspiration')), (0, 3));
    });
    test('righe che tornano: Azione impetuosa e Indomito; Imposizione delle mani 5 × livello; Punti stregoneria', () {
      expect((uses(hero('CLS005', 2), 'actionSurge'), uses(hero('CLS005', 17), 'actionSurge'), uses(hero('CLS005', 17), 'indomitable')), (1, 2, 3));
      expect(uses(hero('CLS009', 7), 'layOnHands'), 35);
      expect(uses(hero('CLS011', 6), 'fontOfMagic'), 6);
    });
    test('specie, talento e sottoclasse', () {
      final orc = hero('CLS012', 5, species: const SpeciesPick('SPC008'), subclass: 'SCL012', feats: const [FeatPick('TLN048', source: FeatSource.background)]);
      expect((uses(orc, 'adrenalineRush'), uses(orc, 'relentlessEndurance'), uses(orc, 'TLN048')), (3, 1, 1));
      expect(view(hero('CLS012', 6, subclass: 'SCL012')).uses.map((u) => u.key), contains('darkOnesOwnLuck'));
      final tiefling = view(hero('CLS012', 3, species: const SpeciesPick('SPC009', option: 'abyssal'))).uses.where((u) => u.key.startsWith('SPL'));
      expect([for (final u in tiefling) u.max], [1]); // al 3º uno solo, al 5º due
    });
    test('ogni chiave della tabella è un privilegio che esiste, e i numeri ci sono dal suo livello al 20º', () {
      final seen = <String>{};
      for (var n = 1; n <= 12; n++) {
        final id = 'CLS${'$n'.padLeft(3, '0')}', sub = 'SCL${'$n'.padLeft(3, '0')}';
        for (var level = 1; level <= 20; level++) {
          final c = hero(id, level, subclass: level >= 3 ? sub : null), v = view(c);
          for (final u in v.uses) {
            expect(u.max, greaterThan(0), reason: '$id $level ${u.key}');
            seen.add(u.key);
          }
          expect(v.hp, isNotNull);
          // Tutto speso si può salvare, e il lungo rimette tutto a posto.
          final spent = c.withState(GameState(
              damage: v.hp!.max,
              slots: {for (final g in v.slots) g.key: g.max},
              hitDice: {for (final d in v.hitDice) d.classId: d.max},
              uses: {for (final u in v.uses) u.key: u.max}));
          expect(validateCharacter(spent), isEmpty);
          expect(view(rest(spent, long: true)).uses.every((u) => u.left == u.max), isTrue);
        }
      }
      expect(seen, containsAll(featureUses.keys));
    });
  });
}
