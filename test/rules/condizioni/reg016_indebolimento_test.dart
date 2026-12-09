// REG016 — Indebolimento: lib/rules/condizioni/reg016_indebolimento.dart.
// Esempio della regola: livello 3 → −6 ai d20.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG016: Indebolimento', () {
    expect(exhaustionD20Penalty(3), -6);
    expect(exhaustionIsDeath(6), isTrue);
    expect(exhaustionIsDeath(5), isFalse);
  });
}
