// REG087 — Colpo senz'armi (SRD 5.2.1 p. 190).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempio', () {
    expect(unarmedAttackBonus(3, 2).value, 5);
    expect(unarmedDamage(3), 4);
    expect(unarmedDamage(-2), 0);
    expect(unarmedSaveDc(3, 2).value, 13);
    expect(canGrappleOrShove(CreatureSize.medium, CreatureSize.large), isTrue);
    expect(canGrappleOrShove(CreatureSize.medium, CreatureSize.huge), isFalse);
  });
}
