// REG028 — Acquisto a punti: lib/rules/caratteristiche/reg028_acquisto_punti.dart.
// Esempio della regola: 15, 15, 15, 8, 8, 8 → 27 punti (validi); un 14 costa 7.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG028: Acquisto a punti', () {
    final max = {Ast.str: 15, Ast.dex: 15, Ast.con: 15, Ast.int_: 8, Ast.wis: 8, Ast.cha: 8};
    expect(pointBuyCost(max), 27);
    expect(isValidPointBuy(max), isTrue);
    expect(pointBuyCosts[14], 7);
    expect(isValidPointBuy({...max, Ast.int_: 9}), isFalse); // 28 punti
    expect(() => pointBuyCost({Ast.str: 16}), throwsRangeError);
  });
}
