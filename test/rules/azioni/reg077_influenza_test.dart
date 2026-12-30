// REG077 — Influenza: CD 15 o Intelligenza, vantaggio dall'atteggiamento (SRD 5.2.1 p. 184).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(influenceDc(18), 18);
    expect(influenceDc(6), 15);
    expect(influenceDc(15), 15);
    expect(attitudeAdvantage(Attitude.friendly), 1);
    expect(attitudeAdvantage(Attitude.hostile), -1);
    expect(influenceNeedsCheck(Willingness.willing), isFalse);
    expect(influenceNeedsCheck(Willingness.hesitant), isTrue);
  });
}
