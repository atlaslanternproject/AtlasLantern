// REG006 — Ispirazione eroica: lib/rules/tiri/reg006_ispirazione_eroica.dart.
// Esempio della regola: [4, 17] ritirando il secondo con 2 → [4, 2].
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG006: Ispirazione eroica', () {
    expect(heroicReroll([4, 17], 1, 2), [4, 2]);
  });
}
