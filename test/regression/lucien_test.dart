// PROVA FISSA "LUCIEN" (Questionario 10, 08/12/2026): test di regressione con un
// personaggio vero — Lucien Vael, Tiefling, Warlock + Mago — da far girare PRIMA DI
// OGNI PUBBLICAZIONE (fa parte di `flutter test`).
//
// STATO: struttura pronta. I VALORI SOTTO SONO PROVVISORI (inventati solo per
// provare il Motore di base): quando si arriva ai personaggi il proprietario darà la
// scheda vera e questi numeri si sostituiscono (riga per riga, qui sotto).
// Ogni volta che il Motore cresce (danni, PF, condizioni, riposi) si aggiunge qui
// un controllo sullo stesso personaggio.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/condition_effects.dart';
import 'package:atlaslantern_flutter/rules/ability.dart';
import 'package:atlaslantern_flutter/rules/conditions.dart';
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:atlaslantern_flutter/rules/d20_test.dart';
import 'package:atlaslantern_flutter/rules/damage.dart';
import 'package:atlaslantern_flutter/rules/hit_points.dart';
import 'package:atlaslantern_flutter/rules/resistance.dart';
import 'package:atlaslantern_flutter/rules/rest.dart';
import 'package:atlaslantern_flutter/rules/explain.dart';
import 'package:atlaslantern_flutter/rules/outcome.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scheda di Lucien. PROVVISORIA: da sostituire con i dati veri del proprietario.
class _Lucien {
  static const scores = {
    Ability.str: 8, Ability.dex: 14, Ability.con: 13,
    Ability.int_: 16, Ability.wis: 10, Ability.cha: 16,
  };
  static const level = 5; // es. Warlock 3 + Mago 2 (provvisorio)
  static const saveProficiencies = {Ability.wis, Ability.cha}; // dalla prima classe (Warlock)
  static const maxHp = 32; // provvisorio
  // Tiefling (eredità infernale): resistenza al fuoco.
  static const defenses = DamageDefenses(resistances: {DamageType.fire});
}

int _mod(Ability a) => abilityModifier(_Lucien.scores[a]!);

void main() {
  group('Lucien Vael (valori provvisori)', () {
    test('modificatori e competenza', () {
      expect(_mod(Ability.str), -1);
      expect(_mod(Ability.dex), 2);
      expect(_mod(Ability.int_), 3);
      expect(_mod(Ability.cha), 3);
      expect(proficiencyBonus(_Lucien.level), 3);
    });

    test('CD degli incantesimi: Carisma (Warlock) e Intelligenza (Mago)', () {
      final pb = proficiencyBonus(_Lucien.level);
      expect(saveDc(abilityMod: _mod(Ability.cha), proficiency: pb), 14);
      expect(saveDc(abilityMod: _mod(Ability.int_), proficiency: pb), 14);
      expect(spellAttackBonus(abilityMod: _mod(Ability.cha), proficiency: pb), 6);
    });

    test('tiro salvezza su Saggezza con svantaggio contro CD 15, spiegato', () {
      final pb = _Lucien.saveProficiencies.contains(Ability.wis) ? proficiencyBonus(_Lucien.level) : 0;
      final roll = resolveD20Test(
        D20TestInput(kind: D20TestKind.save, abilityMod: _mod(Ability.wis), proficiency: pb,
            mode: RollMode.disadvantage),
        [18, 12],
      );
      expect(roll.kept, 12);
      expect(formula(roll.total), '12 + 3 = 15');
      final o = resolveOutcome(
          kind: D20TestKind.save, natural: roll.kept, total: roll.total.value, target: 15);
      expect(o.isSuccess, isTrue);
    });

    test('palla di fuoco da 23: resistenza, PF, concentrazione, riposo lungo', () {
      final dmg = applyDefenses(23, DamageType.fire, _Lucien.defenses).value;
      expect(dmg, 11);
      final hit = const HitPoints(current: _Lucien.maxHp, max: _Lucien.maxHp).takeDamage(dmg);
      expect(hit.hp.current, 21);
      expect(hit.instantDeath, isFalse);
      expect(concentrationDc(dmg), 10);
      final rested = RestState(hp: hit.hp, hitDiceLeft: 2, hitDiceMax: _Lucien.level).longRest();
      expect(rested.hp.current, _Lucien.maxHp);
      expect(rested.hitDiceLeft, _Lucien.level);
    });

    test('avvelenato e indebolito (livello 1): prova di Intelligenza con svantaggio e −2', () {
      final pack = CompendiumPack.fromJson(jsonDecode(
          File('assets/compendium/conditions_srd.json').readAsStringSync()) as Map<String, Object?>);
      final mode = modeWithConditions(RollMode.normal, {Condition.poisoned, Condition.exhaustion},
          conditionEffectsFrom(pack.entries));
      expect(mode, RollMode.disadvantage);
      final roll = resolveD20Test(
          D20TestInput(kind: D20TestKind.check, abilityMod: _mod(Ability.int_), mode: mode, exhaustionLevel: 1),
          [15, 6]);
      expect(formula(roll.total), '6 + 3 − 2 = 7');
    });
  });
}
