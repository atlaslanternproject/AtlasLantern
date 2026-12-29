// REG108 — Scurovisione (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('entro e oltre la gittata', () {
    expect(lightWithDarkvision(LightLevel.darkness, darkvisionFt: 60, distanceFt: 30), LightLevel.dim);
    expect(lightWithDarkvision(LightLevel.dim, darkvisionFt: 60, distanceFt: 60), LightLevel.bright);
    expect(lightWithDarkvision(LightLevel.darkness, darkvisionFt: 60, distanceFt: 65), LightLevel.darkness);
    expect(lightWithDarkvision(LightLevel.dim, darkvisionFt: 0, distanceFt: 5), LightLevel.dim);
    expect(seesOnlyGray(LightLevel.darkness, darkvisionFt: 60, distanceFt: 10), isTrue);
  });
}
