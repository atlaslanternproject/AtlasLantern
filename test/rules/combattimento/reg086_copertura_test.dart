// REG086 — Copertura (SRD 5.2.1 p. 15).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('gradi e copertura migliore', () {
    expect(coverBonus(Cover.half), 2);
    expect(coverBonus(Cover.threeQuarters), 5);
    expect(coverBonus(Cover.total), isNull);
    expect(bestCover([Cover.half, Cover.threeQuarters]), Cover.threeQuarters);
    expect(bestCover([]), Cover.none);
  });
}
