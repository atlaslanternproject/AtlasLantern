// REG092 — Combattere in sella (SRD 5.2.1 p. 15).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(mountCost(30), 15);
    expect(mountCost(25), 12);
    expect(canBeMount(CreatureSize.medium, CreatureSize.large), isTrue);
    expect(canBeMount(CreatureSize.medium, CreatureSize.medium), isFalse);
    expect(fallOffMountDc, 10);
  });
}
