// REG026 — Serie standard (e metodi permessi dal DM): lib/rules/caratteristiche/reg026_serie_standard.dart.
// Esempio della regola: FOR 15, DES 14, COS 13, INT 12, SAG 10, CAR 8 → valida; due 15 → non valida.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG026: Serie standard (e metodi permessi dal DM)', () {
    expect(standardArray, [15, 14, 13, 12, 10, 8]);
    final ok = {Ast.str: 15, Ast.dex: 14, Ast.con: 13, Ast.int_: 12, Ast.wis: 10, Ast.cha: 8};
    expect(isStandardArrayAssignment(ok), isTrue);
    expect(isStandardArrayAssignment({...ok, Ast.dex: 15}), isFalse);
    expect(ScoreMethod.values.length, 3);
  });
}
