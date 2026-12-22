// DMG001–DMG013 (lib/rules/danni/dmg.dart): codici = voci del compendio, ognuno con
// colore e simbolo (il colore non è mai l'unico segno).
import 'package:atlaslantern_flutter/core/theme/atlas_damage_colors.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/damage_symbol.dart';
import 'package:atlaslantern_flutter/rules/danni/dmg.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  test('13 tipi, codici e nomi uguali alle voci', () {
    final entries = packEntries('rules_srd.json', 'damage_type');
    expect([for (final d in Dmg.values) d.code], [for (final e in entries) e.id]);
    expect([for (final e in entries) e.data['code']], [for (final d in Dmg.values) d.name]);
    expect(Dmg.fire.code, 'DMG004');
  });

  test('ogni tipo ha un simbolo diverso e un colore scuro e chiaro', () {
    expect(damageSymbols.keys.toSet(), {for (final d in Dmg.values) d.name});
    expect(damageSymbols.values.toSet().length, Dmg.values.length);
    expect(damageColorCodes.toSet(), {for (final d in Dmg.values) d.name});
    for (final d in Dmg.values) {
      expect(damageColor(d.name, light: true), isNotNull);
      expect(damageColor(d.name, light: false), isNotNull);
    }
  });
}
