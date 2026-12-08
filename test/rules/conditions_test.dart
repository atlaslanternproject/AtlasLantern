// Test del Motore di base 3: condizioni (lib/rules/conditions.dart) lette dal
// pacchetto vero assets/compendium/conditions_srd.json. Un caso per condizione.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/rules/ability.dart';
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:atlaslantern_flutter/rules/conditions.dart';
import 'package:atlaslantern_flutter/rules/d20_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final pack = CompendiumPack.fromJson(
      jsonDecode(File('assets/compendium/conditions_srd.json').readAsStringSync()) as Map<String, Object?>);
  final effectsOf = {
    for (final e in pack.entries)
      Condition.values.byName(e.data['code']! as String): List<String>.from(e.data['effects']! as List),
  };
  Set<String> fx(Set<Condition> c) => activeEffects(c, effectsOf);
  RollMode mode(D20ConditionEffect e) =>
      resolveRollMode(advantageSources: e.advantage, disadvantageSources: e.disadvantage);

  test('il pacchetto ha tutte le 15 condizioni e solo codici che il motore conosce', () {
    expect(effectsOf.keys.toSet(), Condition.values.toSet());
    final unknown = effectsOf.values.expand((l) => l).where((c) => !knownEffects.contains(c));
    expect(unknown, isEmpty);
  });

  test('Accecato: svantaggio ad attaccare, vantaggio per chi lo attacca, prove a vista fallite', () {
    final f = fx({Condition.blinded});
    expect(mode(d20Effect(f, D20TestKind.attack)), RollMode.disadvantage);
    expect(attackedEffect(f, within5ft: false).advantage, 1);
    expect(d20Effect(f, D20TestKind.check, needsSight: true).autoFail, isTrue);
    expect(d20Effect(f, D20TestKind.check).autoFail, isFalse);
  });

  test('Assordato, Avvelenato, Spaventato', () {
    expect(d20Effect(fx({Condition.deafened}), D20TestKind.check, needsHearing: true).autoFail, isTrue);
    final p = fx({Condition.poisoned});
    expect(mode(d20Effect(p, D20TestKind.attack)), RollMode.disadvantage);
    expect(mode(d20Effect(p, D20TestKind.check)), RollMode.disadvantage);
    expect(mode(d20Effect(p, D20TestKind.save)), RollMode.normal);
    final s = fx({Condition.frightened});
    expect(mode(d20Effect(s, D20TestKind.check)), RollMode.disadvantage);
    expect(mode(d20Effect(s, D20TestKind.check, sourceVisible: false)), RollMode.normal);
  });

  test('Afferrato e Trattenuto: velocità 0; Trattenuto svantaggio ai TS di Destrezza', () {
    final g = fx({Condition.grappled});
    expect(speedWithConditions(30, g), 0);
    expect(mode(d20Effect(g, D20TestKind.attack)), RollMode.disadvantage);
    expect(mode(d20Effect(g, D20TestKind.attack, againstGrappler: true)), RollMode.normal);
    final r = fx({Condition.restrained});
    expect(mode(d20Effect(r, D20TestKind.save, ability: Ability.dex)), RollMode.disadvantage);
    expect(attackedEffect(r, within5ft: false).advantage, 1);
  });

  test('Paralizzato, Stordito, Pietrificato: TS For/Des falliti; critico entro 1,5 m solo Paralizzato', () {
    for (final c in [Condition.paralyzed, Condition.stunned, Condition.petrified]) {
      final f = fx({c});
      expect(d20Effect(f, D20TestKind.save, ability: Ability.str).autoFail, isTrue, reason: c.name);
      expect(d20Effect(f, D20TestKind.save, ability: Ability.wis).autoFail, isFalse, reason: c.name);
      expect(f, contains('no.actions'), reason: '${c.name} include Incapacitato');
    }
    expect(attackedEffect(fx({Condition.paralyzed}), within5ft: true).autoCritOnHit, isTrue);
    expect(attackedEffect(fx({Condition.stunned}), within5ft: true).autoCritOnHit, isFalse);
    expect(fx({Condition.petrified}), contains('resistance.all'));
  });

  test('Privo di sensi: include Incapacitato e Prono, critico entro 1,5 m', () {
    final f = fx({Condition.unconscious});
    expect(f, containsAll(['no.actions', 'crawl.only', 'drops.held']));
    final near = attackedEffect(f, within5ft: true);
    expect(near.autoCritOnHit, isTrue);
    expect(near.advantage, 2); // vantaggio una volta sola comunque (non si somma)
  });

  test('Prono: vantaggio vicino, svantaggio da lontano', () {
    final f = fx({Condition.prone});
    expect(attackedEffect(f, within5ft: true).advantage, 1);
    expect(attackedEffect(f, within5ft: false).disadvantage, 1);
    expect(mode(d20Effect(f, D20TestKind.attack)), RollMode.disadvantage);
  });

  test('Invisibile: vantaggio ad attaccare, svantaggio per chi lo attacca; Affascinato, Incapacitato', () {
    final f = fx({Condition.invisible});
    expect(mode(d20Effect(f, D20TestKind.attack)), RollMode.advantage);
    expect(attackedEffect(f, within5ft: true).disadvantage, 1);
    expect(fx({Condition.charmed}), contains('no.attack.charmer'));
    expect(fx({Condition.incapacitated}), containsAll(['no.actions', 'no.reactions', 'ends.concentration']));
  });

  test('Indebolimento: −2 per livello, −5 ft per livello, morte al 6', () {
    expect(exhaustionD20Penalty(3), -6);
    expect(speedWithConditions(30, fx({Condition.exhaustion}), exhaustionLevel: 2), 20);
    expect(speedWithConditions(30, const {}, exhaustionLevel: 7), 0);
    expect(exhaustionIsDeath(5), isFalse);
    expect(exhaustionIsDeath(6), isTrue);
  });
}
