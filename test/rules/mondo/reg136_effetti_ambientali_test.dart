// REG136 — Effetti ambientali (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('caldo, quota, ghiaccio', () {
    expect(extremeHeatDc(1), 5);
    expect(extremeHeatDc(4), 8);
    expect(frigidWaterSafeMinutes(14), 14);
    expect(highAltitudeTravelHours(3), 6);
    expect(highAltitudeTravelHours(3, acclimated: true), 3);
    expect(thinIceToleranceLb(15), 150);
    expect(thinIceBreaks(160, 150), isTrue);
  });
}
