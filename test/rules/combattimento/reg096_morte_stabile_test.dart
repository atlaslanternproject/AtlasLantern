// REG096 — Morte istantanea e creatura stabile (SRD 5.2.1 pp. 17-18).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempio del testo SRD', () {
    expect(diesFromMassiveDamage(hp: 6, maxHp: 12, damage: 18), isTrue);
    expect(diesFromMassiveDamage(hp: 6, maxHp: 12, damage: 17), isFalse);
    expect(diesFromMassiveDamage(hp: 0, maxHp: 12, damage: 12), isTrue);
    expect(stabilizeDc, 10);
  });
}
