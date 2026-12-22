// REG033 — Usi e cariche: lib/rules/oggetti/reg033_usi_cariche.dart.
// Esempio della regola: 3 cariche su 3, un uso → 2; all'alba tornano 3 se l'oggetto si ricarica all'alba.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG033: Usi e cariche', () {
    const c = Charges(current: 3, max: 3, recharge: Recharge.dawn);
    expect(c.spend().current, 2);
    expect(c.spend().after(RechargeEvent.dawn).current, 3);
    expect(c.spend().after(RechargeEvent.longRest).current, 2);
    expect(const Charges(current: 0, max: 2, recharge: Recharge.shortRest).after(RechargeEvent.longRest).current, 2);
    expect(() => const Charges(current: 0, max: 1).spend(), throwsStateError);
  });
}
