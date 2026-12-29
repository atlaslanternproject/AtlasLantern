// REG114 — In fiamme (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dado e modi per spegnersi', () {
    expect(burningDamageDice, '1d4');
    expect(extinguishCostsAction(Extinguish.stopDropRoll), isTrue);
    expect(extinguishLeavesProne(Extinguish.doused), isFalse);
  });
}
