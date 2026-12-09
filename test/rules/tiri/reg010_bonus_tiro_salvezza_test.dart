// REG010 — Bonus del tiro salvezza: lib/rules/tiri/reg010_bonus_tiro_salvezza.dart.
// Esempio della regola: Destrezza 14 (AST002), competente, livello 5 → +2 + 3 = +5.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG010: Bonus del tiro salvezza', () {
    final e = savingThrowFor(Ast.dex, scores: {Ast.dex: 14}, proficient: {Ast.dex}, level: 5);
    expect(e.value, 5);
    expect(e.steps.first.detail, 'AST002');
    expect(savingThrowBonus(abilityMod: 2, proficient: true, proficiency: 3, bonus: 2).value, 7);
    expect(() => savingThrowFor(Ast.str, scores: const {}, proficient: const {}, level: 1), throwsArgumentError);
  });
}
