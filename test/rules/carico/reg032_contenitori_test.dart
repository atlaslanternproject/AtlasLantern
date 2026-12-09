// REG032 — Contenitori: lib/rules/carico/reg032_contenitori.dart.
// Esempio della regola: zaino da 30 libbre con 32 libbre dentro → avviso.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG032: Contenitori', () {
    expect(containerContentsLb([10, 20, 2]), 32);
    expect(checkContainer('OBJ090', capacityLb: 30, contentsLb: 32)?.rules, 30);
    expect(checkContainer('OBJ090', capacityLb: 30, contentsLb: 30), isNull);
  });
}
