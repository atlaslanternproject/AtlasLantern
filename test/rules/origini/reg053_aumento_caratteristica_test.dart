// REG053 — Aumento dei punteggi di caratteristica: lib/rules/origini/reg053_aumento_caratteristica.dart.
// Esempio della regola: Aumento dei punteggi con FOR 19 e +2 → 20, un punto perso.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'origini_helpers.dart';

void main() {
  AbilityIncrease inc(String id) => AbilityIncrease.fromData(feat(id).data['abilityIncrease'])!;
  const scores = {Ast.str: 19, Ast.dex: 14, Ast.con: 20};

  test('REG053: Aumento dei punteggi, +2 a una o +1 a due, massimo 20', () {
    final asi = inc('TLN009');
    final r = applyIncrease(scores, asi, {Ast.str: 2})!;
    expect(r.scores[Ast.str], 20);
    expect(r.capped, {Ast.str});
    expect(applyIncrease(scores, asi, {Ast.str: 1, Ast.dex: 1})!.scores, {Ast.str: 20, Ast.dex: 15, Ast.con: 20});
    expect(applyIncrease(scores, asi, {Ast.str: 1}), isNull); // né +2 né +1/+1
    expect(applyIncrease(scores, asi, {Ast.str: 2, Ast.dex: 1}), isNull);
  });

  test('REG053: Lottatore solo Forza o Destrezza; doni epici fino a 30', () {
    expect(applyIncrease(scores, inc('TLN052'), {Ast.con: 1}), isNull);
    expect(applyIncrease(scores, inc('TLN052'), {Ast.dex: 1})!.scores[Ast.dex], 15);
    final boon = applyIncrease(scores, inc('TLN038'), {Ast.con: 1})!;
    expect(boon.scores[Ast.con], 21);
    expect(boon.capped, isEmpty);
    expect(applyIncrease(scores, inc('TLN031'), {Ast.str: 1}), isNull); // solo INT, SAG, CAR
  });

  test('REG053: nessun talento senza aumento ha un aumento nei dati', () {
    expect(AbilityIncrease.fromData(feat('TLN005').data['abilityIncrease']), isNull);
  });
}
