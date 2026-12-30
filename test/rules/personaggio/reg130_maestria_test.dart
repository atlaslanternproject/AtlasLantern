// REG130 — Maestria (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bonus', () {
    expect(skillCheckBonus(3, 2, proficient: true, expertise: true).value, 7);
    expect(skillCheckBonus(3, 2, proficient: true).value, 5);
    expect(skillCheckBonus(3, 2, expertise: true).value, 3);
    expect(canGainExpertise(proficient: true, alreadyExpert: true), isFalse);
  });
}
