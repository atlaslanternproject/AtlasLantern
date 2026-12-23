// REG050 — Indossare e togliere: lib/rules/equipaggiamento/reg050_indossare_armature.dart.
// Esempio della regola: Armatura a piastre → 10 minuti e 5 minuti.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG050: minuti per categoria, scudo con azione di Utilizzo', () {
    expect(armorDonDoffMinutes(ArmorCategory.heavy), (don: 10, doff: 5));
    expect(armorDonDoffMinutes(ArmorCategory.medium), (don: 5, doff: 1));
    expect(armorDonDoffMinutes(ArmorCategory.light), (don: 1, doff: 1));
    expect(armorDonDoffMinutes(ArmorCategory.shield), (don: 0, doff: 0));
  });
}
