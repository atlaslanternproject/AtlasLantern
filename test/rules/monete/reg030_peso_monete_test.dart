// REG030 — Peso delle monete: lib/rules/monete/reg030_peso_monete.dart.
// Esempio della regola: 150 monete → 3 libbre (1,5 kg).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG030: Peso delle monete', () {
    expect(coinWeightLb(150), 3);
    expect(coinLoadLb({Coin.gp: 100}, dmCountsCoins: false), 0);
    expect(coinLoadLb({Coin.gp: 100}, dmCountsCoins: true), 2);
  });
}
