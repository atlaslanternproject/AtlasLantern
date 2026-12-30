// REG141 — Creare oggetti non magici (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi del manuale', () {
    expect(craftingMaterialsCp(150000), 75000); // armatura a piastre
    expect(craftingDays(5000).value, 5); // balestra pesante
    expect(craftingDays(150000).value, 150);
    expect(craftingDays(150000, workers: 2).value, 75);
  });
  test('arrotondamenti', () {
    expect(craftingMaterialsCp(2500), 1200); // 25 mo → 12 mo
    expect(craftingMaterialsCp(50), 20); // 5 ma → 2 ma
    expect(craftingMaterialsCp(1), 0);
    expect(craftingDays(1).value, 1);
    expect(craftingDays(1100).value, 2);
    expect(craftingDays(5000, workers: 2).value, 3);
    expect(craftingDays(0).value, 0);
    expect(craftingDays(5000, workers: 0).value, 5);
  });
  test('pozione di guarigione', () {
    expect(healingPotionCostCp, 2500);
    expect(healingPotionDays, 1);
  });
}
