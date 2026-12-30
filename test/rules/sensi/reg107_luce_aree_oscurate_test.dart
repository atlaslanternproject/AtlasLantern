// REG107 — Luce e aree oscurate (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('luce → oscuramento → effetti', () {
    expect(obscurityOfLight(LightLevel.bright), Obscurity.none);
    expect(sightPerceptionDisadvantage(obscurityOfLight(LightLevel.dim)), isTrue);
    expect(blindedWhenLooking(obscurityOfLight(LightLevel.darkness)), isTrue);
    expect(blindedWhenLooking(Obscurity.light), isFalse);
  });
}
