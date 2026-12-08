// Test del Motore di base 2: danni, resistenze, PF, tiri contro la morte, riposi
// (lib/rules/damage.dart, resistance.dart, hit_points.dart, death_saves.dart, rest.dart).
import 'package:atlaslantern_flutter/rules/damage.dart';
import 'package:atlaslantern_flutter/rules/death_saves.dart';
import 'package:atlaslantern_flutter/rules/explain.dart';
import 'package:atlaslantern_flutter/rules/hit_points.dart';
import 'package:atlaslantern_flutter/rules/resistance.dart';
import 'package:atlaslantern_flutter/rules/rest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('danni', () {
    test('2d6 + 3 e critico (dadi doppi, modificatore una volta)', () {
      final d = DamageDice.parse('2d6+3', DamageType.fire)!;
      expect(d.total([4, 5]).value, 12);
      expect(formula(d.total([4, 5])), '9 + 3 = 12');
      expect(d.diceToRoll(critical: true), 4);
      expect(d.total([4, 5, 6, 1], critical: true).value, 19);
      expect(() => d.total([4]), throwsArgumentError);
      expect(() => d.total([7, 1]), throwsRangeError);
    });

    test('mai sotto 0 e lettura del testo', () {
      expect(DamageDice.parse('1d4 − 3', DamageType.piercing)!.total([1]).value, 0);
      expect(DamageDice.parse('3d8', DamageType.radiant)!.modifier, 0);
      expect(DamageDice.parse('palla di fuoco', DamageType.fire), isNull);
      expect(DamageDice.parse('0d6', DamageType.fire), isNull);
    });
  });

  group('resistenze', () {
    const fire = DamageType.fire;
    test('7 con resistenza = 3; vulnerabilità ×2; immunità 0', () {
      expect(applyDefenses(7, fire, const DamageDefenses(resistances: {fire})).value, 3);
      expect(applyDefenses(7, fire, const DamageDefenses(vulnerabilities: {fire})).value, 14);
      expect(applyDefenses(7, fire, const DamageDefenses(immunities: {fire})).value, 0);
      expect(applyDefenses(7, DamageType.cold, const DamageDefenses(resistances: {fire})).value, 7);
    });

    test('ordine: modifiche, poi resistenza, poi vulnerabilità', () {
      const both = DamageDefenses(resistances: {fire}, vulnerabilities: {fire});
      expect(applyDefenses(7, fire, both).value, 6); // 7 → 3 → 6
      expect(applyDefenses(10, fire, const DamageDefenses(resistances: {fire}), flatAdjustment: -3).value, 3);
      expect(applyDefenses(2, fire, const DamageDefenses(), flatAdjustment: -5).value, 0);
    });
  });

  group('punti ferita', () {
    test('prima i temporanei, poi i PF; cure fino al massimo', () {
      const hp = HitPoints(current: 20, max: 30, temp: 5);
      final r = hp.takeDamage(8);
      expect(r.hp.temp, 0);
      expect(r.hp.current, 17);
      expect(r.absorbedByTemp, 5);
      expect(r.hp.heal(100).current, 30);
    });

    test('morte istantanea solo se il danno rimasto è ≥ PF massimi', () {
      const hp = HitPoints(current: 10, max: 20);
      expect(hp.takeDamage(29).instantDeath, isFalse); // resta 19
      expect(hp.takeDamage(30).instantDeath, isTrue); // resta 20
      expect(hp.takeDamage(29).hp.current, 0);
    });

    test('PF temporanei non si sommano', () {
      const hp = HitPoints(current: 10, max: 10, temp: 6);
      expect(hp.gainTemp(4).temp, 6);
      expect(hp.gainTemp(9).temp, 9);
      expect(hp.gainTemp(4, keepNew: true).temp, 4);
    });

    test('CD di concentrazione: 10, metà del danno, massimo 30', () {
      expect(concentrationDc(5), 10);
      expect(concentrationDc(22), 11);
      expect(concentrationDc(23), 11);
      expect(concentrationDc(100), 30);
    });
  });

  group('tiri contro la morte', () {
    test('successi, fallimenti, 1 e 20 naturali', () {
      var s = const DeathSaves();
      s = s.roll(10).saves;
      s = s.roll(15).saves;
      expect(s.roll(12).state, DeathState.stable);
      expect(s.roll(1).saves.failures, 2);
      expect(const DeathSaves(failures: 1).roll(1).state, DeathState.dead);
      expect(const DeathSaves(failures: 2).roll(9).state, DeathState.dead);
      expect(const DeathSaves(failures: 2).roll(20).state, DeathState.revived);
    });

    test('danni a 0 PF: uno o due fallimenti', () {
      expect(const DeathSaves().damaged().failures, 1);
      expect(const DeathSaves(failures: 2).damaged(critical: true).state, DeathState.dead);
    });
  });

  group('riposi', () {
    const tired = RestState(
        hp: HitPoints(current: 5, max: 30, temp: 3), hitDiceLeft: 2, hitDiceMax: 5, exhaustion: 2);

    test('breve: Dadi Vita con minimo 1', () {
      expect(hitDieHealing(1, -2), 1);
      final r = tired.shortRest([6, 3], 2);
      expect(r.hp.current, 5 + 8 + 5);
      expect(r.hitDiceLeft, 0);
      expect(() => tired.shortRest([1, 1, 1], 0), throwsArgumentError);
      expect(
          () => const RestState(hp: HitPoints(current: 0, max: 9), hitDiceLeft: 1, hitDiceMax: 1)
              .shortRest([4], 0),
          throwsStateError);
    });

    test('lungo: tutti i PF e i Dadi Vita, Indebolimento −1', () {
      final r = tired.longRest();
      expect(r.hp.current, 30);
      expect(r.hp.temp, 0);
      expect(r.hitDiceLeft, 5);
      expect(r.exhaustion, 1);
    });

    test('almeno 16 ore tra due riposi lunghi', () {
      final end = DateTime(2026, 12, 8, 8);
      expect(canStartLongRest(null, end), isTrue);
      expect(canStartLongRest(end, end.add(const Duration(hours: 15))), isFalse);
      expect(canStartLongRest(end, end.add(const Duration(hours: 16))), isTrue);
    });
  });
}
