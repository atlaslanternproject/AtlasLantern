// REG054 — Aumento dei punteggi del background: lib/rules/origini/reg054_aumenti_background.dart.
// Esempio della regola: Accolito (INT, SAG, CAR): +2 SAG e +1 CAR, oppure +1 a tutte e tre.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'origini_helpers.dart';

void main() {
  final acolyte = backgroundAbilities(background('BCK001').data['abilities']);
  const scores = {Ast.str: 10, Ast.int_: 12, Ast.wis: 15, Ast.cha: 13};

  test('REG054: Accolito, +2 e +1 oppure +1 a tutte e tre', () {
    expect(acolyte, [Ast.int_, Ast.wis, Ast.cha]);
    final r = applyBackgroundIncrease(scores, acolyte, {Ast.wis: 2, Ast.cha: 1})!;
    expect([r.scores[Ast.wis], r.scores[Ast.cha]], [17, 14]);
    final all = applyBackgroundIncrease(scores, acolyte, {Ast.int_: 1, Ast.wis: 1, Ast.cha: 1})!;
    expect([all.scores[Ast.int_], all.scores[Ast.wis], all.scores[Ast.cha]], [13, 16, 14]);
  });

  test('REG054: solo le tre del background, mai oltre 20', () {
    expect(applyBackgroundIncrease(scores, acolyte, {Ast.str: 2, Ast.wis: 1}), isNull);
    expect(applyBackgroundIncrease(scores, acolyte, {Ast.wis: 2}), isNull); // manca il +1
    expect(applyBackgroundIncrease(scores, acolyte, {Ast.wis: 1, Ast.cha: 1}), isNull);
    final r = applyBackgroundIncrease({Ast.wis: 19, Ast.cha: 10}, acolyte, {Ast.wis: 2, Ast.cha: 1})!;
    expect(r.scores[Ast.wis], 20);
    expect(r.capped, {Ast.wis});
  });
}
