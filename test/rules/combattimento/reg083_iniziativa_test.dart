// REG083 — Iniziativa e sorpresa (SRD 5.2.1 p. 13, 184).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('punteggio fisso e sorpresa', () {
    expect(initiativeScore(3).value, 13);
    expect(initiativeScore(3, advantage: -1).value, 8);
    expect(initiativeScore(-1, advantage: 1).value, 14);
    expect(initiativeAdvantage(surprised: true), -1);
    expect(initiativeAdvantage(invisible: true), 1);
    expect(initiativeAdvantage(surprised: true, invisible: true), 0);
  });
}
