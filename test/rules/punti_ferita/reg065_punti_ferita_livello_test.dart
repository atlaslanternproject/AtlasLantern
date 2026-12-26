// REG065: punti ferita al 1° livello e a ogni livello successivo (24/12/2026), SRD 5.2.1 p. 23.
// Se fallisce: lib/rules/punti_ferita/reg065_punti_ferita_livello.dart.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('1° livello: massimo del Dado Vita + modificatore di Costituzione', () {
    expect(firstLevelHitPoints(12, 2), 14);
    expect(firstLevelHitPoints(6, -1), 5);
  });

  test('valore fisso per livello: d6 4, d8 5, d10 6, d12 7', () {
    expect([6, 8, 10, 12].map(fixedHitPointsPerLevel), [4, 5, 6, 7]);
  });

  test('livello successivo: tiro + Costituzione, almeno 1', () {
    expect(levelUpHitPoints(3, 2), 5);
    expect(levelUpHitPoints(1, -3), 1);
  });

  test('punti ferita massimi con il valore fisso: Barbaro di 5° livello con Cos +2 = 14 + 4×9', () {
    expect(fixedMaxHitPoints(12, 2, 5), 14 + 4 * 9);
    expect(fixedMaxHitPoints(8, 0, 1), 8);
  });

  test('Dado Vita non valido o livello fuori da 1–20: errore', () {
    expect(() => firstLevelHitPoints(7, 0), throwsArgumentError);
    expect(() => fixedMaxHitPoints(8, 0, 21), throwsRangeError);
  });
}
