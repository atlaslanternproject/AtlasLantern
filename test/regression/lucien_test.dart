// PROVA FISSA "LUCIEN" (Questionario 10): test di regressione con un personaggio vero,
// Lucien Vael (Tiefling abissale, Warlock 5 / Mago 1, livello 6), da far girare PRIMA
// DI OGNI PUBBLICAZIONE (fa parte di `flutter test`).
// Dati veri dal 08/12/2026 (scheda del proprietario, fuori dal repository:
// risorse/database/lucien_scheda.md, sezioni A–D). Qui solo NUMERI e codici: niente
// nomi di contenuti fuori SRD (il repository è pubblico).
// - Sezione C = risultati attesi dal Motore (attacchi, danni, tiri salvezza).
// - Sezioni B e D = dove le regole 2024 danno altro, la scheda RESTA com'è: la prova
//   controlla che Atlas dia l'AVVISO (sheet = valore del giocatore, rules = regole).
// Se fallisce: lib/rules/ (bonuses.dart, sheet_checks.dart, …) o la scheda qui sotto.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/condition_effects.dart';
import 'package:atlaslantern_flutter/rules/ability.dart';
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:atlaslantern_flutter/rules/bonuses.dart';
import 'package:atlaslantern_flutter/rules/conditions.dart';
import 'package:atlaslantern_flutter/rules/d20_test.dart';
import 'package:atlaslantern_flutter/rules/damage.dart';
import 'package:atlaslantern_flutter/rules/explain.dart';
import 'package:atlaslantern_flutter/rules/hit_points.dart';
import 'package:atlaslantern_flutter/rules/outcome.dart';
import 'package:atlaslantern_flutter/rules/resistance.dart';
import 'package:atlaslantern_flutter/rules/rest.dart';
import 'package:atlaslantern_flutter/rules/sheet_checks.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scheda di Lucien (valori del giocatore, sezione A).
class _Lucien {
  static const scores = {
    Ability.str: 10, Ability.dex: 14, Ability.con: 14,
    Ability.int_: 14, Ability.wis: 14, Ability.cha: 18,
  };
  static const level = 6, warlockLevel = 5, wizardLevel = 1;
  static const saveProficiencies = {Ability.wis, Ability.cha}; // dalla prima classe
  static const itemSaveBonus = 2; // mantello +1, collana +1 (tiri salvezza)
  static const itemCheckBonus = 1; // collana +1 (prove di caratteristica)
  static const maxHp = 40, hitDice = 6; // 5d8 + 1d6
  static const defenses = DamageDefenses(resistances: {DamageType.poison});
  // Valori scritti sulla scheda che le regole calcolano diversamente (sezione B/D).
  static const passivePerception = 14;
  static const warlockPrepared = 7, warlockPreparedLimit = 6;
  static const classFeats = 0;
}

int _mod(Ability a) => abilityModifier(_Lucien.scores[a]!);
final _pb = proficiencyBonus(_Lucien.level);

void main() {
  group('Lucien Vael (scheda vera)', () {
    test('modificatori e competenza', () {
      expect([for (final a in Ability.values) _mod(a)], [0, 2, 2, 2, 2, 4]);
      expect(_pb, 3);
    });

    test('incantesimi: Warlock CD 15 / +7, Mago CD 13 / +5', () {
      expect(saveDc(abilityMod: _mod(Ability.cha), proficiency: _pb), 15);
      expect(spellAttackBonus(abilityMod: _mod(Ability.cha), proficiency: _pb), 7);
      expect(saveDc(abilityMod: _mod(Ability.int_), proficiency: _pb), 13);
      expect(spellAttackBonus(abilityMod: _mod(Ability.int_), proficiency: _pb), 5);
    });

    test('tiri salvezza (sezione C): FOR +2, DES +4, COS +4, INT +4, SAG +7, CAR +9', () {
      final saves = [
        for (final a in Ability.values)
          savingThrowBonus(
            abilityMod: _mod(a),
            proficient: _Lucien.saveProficiencies.contains(a),
            proficiency: _pb,
            bonus: _Lucien.itemSaveBonus,
          ).value,
      ];
      expect(saves, [2, 4, 4, 4, 7, 9]);
    });

    test('attacchi e danni (sezione C)', () {
      final scale = cantripScale(_Lucien.level);
      expect(scale, 2); // livello 6: due raggi / due dadi
      // Deflagrazione occulta: +7, 2 raggi da 1d10 forza (niente CAR ai danni).
      const beam = DamageDice(count: 1, sides: 10, type: DamageType.force);
      expect(beam.total([7]).value, 7);
      // Tocco gelido 2d10 necrotici (+7); Raggio di gelo 2d8 freddo (+5);
      // Spruzzo velenoso 2d12 veleno; trucchetto del Mago con TS: 2 dadi.
      expect([for (final sides in [10, 8, 12]) DamageDice(count: scale, sides: sides, type: DamageType.cold).count],
          [2, 2, 2]);
      // Pugnale +5, 1d4+2 perforanti (DES). Falcetto +3, 1d4 taglienti (FOR).
      expect(weaponAttackBonus(abilityMod: _mod(Ability.dex), proficient: true, proficiency: _pb).value, 5);
      expect(formula(DamageDice.parse('1d4+2', DamageType.piercing)!.total([3])), '3 + 2 = 5');
      expect(weaponAttackBonus(abilityMod: _mod(Ability.str), proficient: true, proficiency: _pb).value, 3);
      expect(DamageDice.parse('1d4', DamageType.slashing)!.total([3]).value, 3);
    });

    test('avvisi "secondo le regole 2024": la scheda resta del giocatore (sezioni B e D)', () {
      final notices = [
        // Scelte del giocatore ("tieni come è ora"): solo promemoria.
        checkPrepared('prepared.warlock',
            sheet: _Lucien.warlockPrepared, limit: _Lucien.warlockPreparedLimit),
        checkClassFeats('class_feat.warlock', classLevel: _Lucien.warlockLevel, recorded: _Lucien.classFeats),
        checkPresent('species_spell_ability', present: false, kind: NoticeKind.choice),
        // Correzioni sicure: suggerimenti da confermare.
        checkValue('passive_perception',
            sheet: _Lucien.passivePerception,
            rules: passivePerception(
                    wisMod: _mod(Ability.wis), proficient: true, proficiency: _pb, bonus: _Lucien.itemCheckBonus)
                .value),
        checkPresent('background_tools', present: false),
        checkPresent('background_bonus', present: false),
        checkSubclass('subclass.wizard', classLevel: _Lucien.wizardLevel, hasSubclass: true),
        checkPresent('attunement', present: false),
      ];
      expect(notices, everyElement(isNotNull));
      final byCode = {for (final n in notices.nonNulls) n.code: n};
      for (final code in ['prepared.warlock', 'class_feat.warlock', 'species_spell_ability']) {
        expect(byCode[code]!.kind, NoticeKind.choice, reason: code);
      }
      expect([byCode['prepared.warlock']!.sheet, byCode['prepared.warlock']!.rules], [7, 6]);
      expect([byCode['class_feat.warlock']!.sheet, byCode['class_feat.warlock']!.rules], [0, 1]);
      // Percezione passiva: la scheda dice 14 e RESTA 14; le regole danno 16
      // (10 + SAG 2 + competenza 3 + collana 1: +1 a tutte le prove). Il mantello
      // non conta: vale solo per i tiri salvezza (decisione del proprietario, 08/12).
      final pp = byCode['passive_perception']!;
      expect([pp.kind, pp.sheet, pp.rules], [NoticeKind.suggestion, 14, 16]);
      expect(_Lucien.passivePerception, 14);
      // Dove la scheda coincide con le regole: nessun avviso.
      expect(checkValue('proficiency', sheet: 3, rules: _pb), isNull);
      expect(checkPrepared('prepared.wizard', sheet: 4, limit: 4), isNull);
    });

    test('tiro salvezza su Saggezza con svantaggio contro CD 15, spiegato', () {
      final roll = resolveD20Test(
        D20TestInput(kind: D20TestKind.save, abilityMod: _mod(Ability.wis), proficiency: _pb,
            bonus: _Lucien.itemSaveBonus, mode: RollMode.disadvantage),
        [18, 12],
      );
      expect(roll.kept, 12);
      expect(roll.total.value, 19);
      final o = resolveOutcome(
          kind: D20TestKind.save, natural: roll.kept, total: roll.total.value, target: 15);
      expect(o.isSuccess, isTrue);
    });

    test('23 danni da veleno: resistenza, PF, concentrazione, riposo lungo', () {
      final dmg = applyDefenses(23, DamageType.poison, _Lucien.defenses).value;
      expect(dmg, 11);
      final hit = const HitPoints(current: _Lucien.maxHp, max: _Lucien.maxHp).takeDamage(dmg);
      expect(hit.hp.current, 29);
      expect(hit.instantDeath, isFalse);
      expect(concentrationDc(dmg), 10);
      final rested = RestState(hp: hit.hp, hitDiceLeft: 2, hitDiceMax: _Lucien.hitDice).longRest();
      expect(rested.hp.current, _Lucien.maxHp);
      expect(rested.hitDiceLeft, _Lucien.hitDice);
    });

    test('avvelenato e indebolito (livello 1): prova di Intelligenza con svantaggio e −2', () {
      final pack = CompendiumPack.fromJson(jsonDecode(
          File('assets/compendium/conditions_srd.json').readAsStringSync()) as Map<String, Object?>);
      final mode = modeWithConditions(RollMode.normal, {Condition.poisoned, Condition.exhaustion},
          conditionEffectsFrom(pack.entries));
      expect(mode, RollMode.disadvantage);
      final roll = resolveD20Test(
          D20TestInput(kind: D20TestKind.check, abilityMod: _mod(Ability.int_), mode: mode,
              bonus: _Lucien.itemCheckBonus, exhaustionLevel: 1),
          [15, 6]);
      expect(roll.total.value, 6 + 2 + 1 - 2);
    });
  });
}
