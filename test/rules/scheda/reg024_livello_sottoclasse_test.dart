// REG024 — Livello della sottoclasse: lib/rules/scheda/reg024_livello_sottoclasse.dart.
// Esempio della regola: sottoclasse al livello 2 → avviso "dal livello 3".
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG024: Livello della sottoclasse', () {
    expect(checkSubclass('sub', classLevel: 2, hasSubclass: true)?.rules, 3);
    expect(checkSubclass('sub', classLevel: 3, hasSubclass: true), isNull);
  });
}
