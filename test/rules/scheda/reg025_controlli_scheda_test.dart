// REG025 — Controlli della scheda: lib/rules/scheda/reg025_controlli_scheda.dart.
// Esempio della regola: Percezione passiva 13 sulla scheda, 14 per le regole → suggerimento (13 → 14).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG025: Controlli della scheda', () {
    final n = checkValue('passive_perception', sheet: 13, rules: 14)!;
    expect([n.kind, n.sheet, n.rules], [NoticeKind.suggestion, 13, 14]);
    expect(checkValue('x', sheet: 14, rules: 14), isNull);
    expect(checkPrepared('p', sheet: 5, limit: 4)?.kind, NoticeKind.choice);
    expect(checkPresent('x', present: false)?.code, 'x');
  });
}
