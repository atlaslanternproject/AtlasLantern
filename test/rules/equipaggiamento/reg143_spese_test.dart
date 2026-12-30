// REG143 — Spese: stile di vita, gregari, incantesimi a pagamento (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stile di vita', () {
    expect(lifestyleCostCp(Lifestyle.modest, 7), 700);
    expect(lifestyleCostCp(Lifestyle.wretched, 30), 0);
    expect(lifestyleCostCp(Lifestyle.aristocratic, 1), 1000);
  });
  test('gregari e messaggero', () {
    expect(hirelingCostCp(skilled: true, days: 3), 600);
    expect(hirelingCostCp(skilled: false, days: 3, count: 2), 120);
    expect(messengerCostCp(10), 20);
    expect(messengerCostCp(2.5), 6);
  });
  test('incantesimi a pagamento', () {
    expect(spellcastingServiceCp(0), 3000);
    expect(spellcastingServiceCp(2), 20000);
    expect(spellcastingServiceCp(5), 200000);
    expect(spellcastingServiceCp(9, componentsCp: 2500), 10002500);
    expect(spellcastingServiceCp(10), isNull);
    expect(spellcastingAvailable(3, Settlement.village), isFalse);
    expect(spellcastingAvailable(3, Settlement.town), isTrue);
    expect(spellcastingAvailable(6, Settlement.town), isFalse);
    expect(spellcastingAvailable(9, Settlement.city), isTrue);
  });
}
