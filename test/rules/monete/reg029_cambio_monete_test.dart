// REG029 — Cambio monete: lib/rules/monete/reg029_cambio_monete.dart.
// Esempio della regola: 3 mp + 5 ma + 7 mr → 3.057 mr = 30,57 mo; cambiate: 30 mo, 5 ma, 7 mr.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG029: Cambio monete', () {
    final purse = {Coin.pp: 3, Coin.sp: 5, Coin.cp: 7};
    expect(totalCp(purse), 3057);
    expect(valueIn(Coin.gp, totalCp(purse)), 30.57);
    expect(exchangeToGold(purse), {Coin.gp: 30, Coin.sp: 5, Coin.cp: 7});
    expect(totalCp(exchangeToGold({Coin.ep: 3})), 150);
  });
}
