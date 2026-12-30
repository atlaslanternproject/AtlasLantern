// REG146 — Competenza nelle armi (SRD 5.2.1 p. 89) sulle armi vere: Ladro, Monaco, Mago, Guerriero.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../classi/classi_helpers.dart';
import '../fondamenta_helpers.dart';

void main() {
  final weapons = {for (final e in packEntries('weapons_srd.json', 'weapon')) e.id: e.data};
  bool can(String cls, String weapon) => isWeaponProficient(klass(cls).weapons, weapons[weapon]!);

  test('stocco, spadone, spada corta, pugnale', () {
    expect([can('CLS006', 'WPN030'), can('CLS006', 'WPN029'), can('CLS006', 'WPN027')], [true, false, true]);
    expect([can('CLS008', 'WPN030'), can('CLS008', 'WPN027')], [false, true], reason: 'Monaco: solo leggere');
    expect([can('CLS007', 'WPN008'), can('CLS007', 'WPN027')], [true, false]);
    expect(weapons.keys.every((w) => can('CLS005', w)), isTrue);
  });
}
