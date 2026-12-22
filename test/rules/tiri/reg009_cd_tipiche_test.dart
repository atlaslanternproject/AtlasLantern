// REG009 — Classi Difficoltà tipiche: lib/rules/tiri/reg009_cd_tipiche.dart.
// Esempio della regola: media → 15.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG009: Classi Difficoltà tipiche', () {
    expect(typicalDifficultyClasses['medium'], 15);
    expect([minDc, maxDc], [5, 30]);
  });
}
