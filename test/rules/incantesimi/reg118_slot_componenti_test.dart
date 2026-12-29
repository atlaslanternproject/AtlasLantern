// REG118 — Slot, componenti e focus (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('slot', () {
    expect(slotFits(1, 2), isTrue);
    expect(slotFits(3, 2), isFalse);
    expect(slotFits(0, 1), isFalse);
    expect(canExpendSlotThisTurn(1), isFalse);
  });
  test('componenti', () {
    expect(componentsMet(verbal: true, canSpeak: false), isFalse);
    expect(componentsMet(material: true, hasPouchOrFocus: true), isTrue);
    expect(componentsMet(material: true, materialPaid: true, hasPouchOrFocus: true), isFalse);
    expect(componentsMet(somatic: true, handFree: false), isFalse);
  });
}
