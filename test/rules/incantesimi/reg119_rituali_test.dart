// REG119 — Rituali (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rituale', () {
    expect(canCastAsRitual(ritualTag: true, prepared: false), isFalse);
    expect(canCastAsRitual(ritualTag: true, prepared: true), isTrue);
    expect(ritualCastingMinutes(0), 10);
    expect(ritualCastingMinutes(1), 11);
  });
}
