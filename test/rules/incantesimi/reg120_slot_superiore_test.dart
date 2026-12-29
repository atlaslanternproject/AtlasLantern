// REG120 — Lanciare con uno slot superiore (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('livello del lancio', () {
    expect(castLevel(1, 3), 3);
    expect(castLevel(3, 2), isNull);
    expect(levelsAboveBase(1, 3), 2);
    expect(levelsAboveBase(3, 3), 0);
  });
}
