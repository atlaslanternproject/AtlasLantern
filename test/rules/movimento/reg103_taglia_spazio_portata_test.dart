// REG103 — Taglia, spazio occupato e portata (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(spaceFt(CreatureSize.large), 10);
    expect(spaceSquares(CreatureSize.gargantuan), 16);
    expect(canMoveThrough(CreatureSize.medium, CreatureSize.huge), isTrue);
    expect(canMoveThrough(CreatureSize.medium, CreatureSize.large), isFalse);
    expect(canMoveThrough(CreatureSize.medium, CreatureSize.large, ally: true), isTrue);
    expect(creatureSpaceIsDifficult(CreatureSize.medium), isTrue);
    expect(creatureSpaceIsDifficult(CreatureSize.tiny), isFalse);
  });
}
