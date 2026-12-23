// REG045 — Padronanze: lib/rules/equipaggiamento/reg045_padronanze.dart.
// Esempio della regola: Rovesciamento con FOR +3 e competenza +2 → CD 13.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG045: Rovesciamento, Colpo di striscio, Spinta, Lentezza', () {
    expect(toppleDc(abilityMod: 3, proficiency: 2).value, 13);
    expect(grazeDamage(3), 3);
    expect(grazeDamage(0), 0);
    expect(grazeDamage(-1), 0);
    expect(pushDistanceFt(CreatureSize.large), 10);
    expect(pushDistanceFt(CreatureSize.huge), 0);
    expect(slowReduction(1), 10);
    expect(slowReduction(3), 10); // non si somma
    expect(slowReduction(0), 0);
  });
}
