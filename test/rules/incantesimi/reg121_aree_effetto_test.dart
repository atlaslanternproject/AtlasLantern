// REG121 — Aree di effetto (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('forme', () {
    expect(originAlwaysIncluded(AreaShape.sphere), isTrue);
    expect(originAlwaysIncluded(AreaShape.cone), isFalse);
    expect(coneWidthAt(15, lengthFt: 15), 15);
    expect(coneWidthAt(20, lengthFt: 15), 0);
    expect(emanationMoves(instantaneous: true), isFalse);
  });
}
