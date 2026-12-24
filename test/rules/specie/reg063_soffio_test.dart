// REG063: Soffio del dragonide (CD, dadi per livello, tipo dalla discendenza) e resistenze.
// Se fallisce: lib/rules/specie/reg063_soffio.dart o i dati delle specie.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'specie_helpers.dart';

void main() {
  test('CD 8 + Costituzione + competenza; dadi 1, 2, 3, 4 ai livelli 1, 5, 11, 17', () {
    expect(breathWeaponDc(conMod: 2, level: 5), 13);
    expect(breathWeaponDc(conMod: 0, level: 1), 10);
    expect([for (final l in [1, 4, 5, 11, 17, 20]) breathWeaponDice(l)], [1, 1, 2, 3, 4, 4]);
  });

  test('discendenza: rosso → fuoco, argento → freddo; i dieci draghi della tabella', () {
    final d = species('SPC002');
    expect(ancestryDamage(d, 'red'), Dmg.byCode('DMG004'));
    expect(ancestryDamage(d, 'silver'), Dmg.byCode('DMG003'));
    expect(ancestryDamage(d, null), isNull);
    expect(d.options.length, 10);
    expect(speciesResistances(d, option: 'green'), {Dmg.byCode('DMG009')});
  });

  test('resistenze: Nano veleno, Tiefling ctonio necrotici, Umano nessuna', () {
    expect(speciesResistances(species('SPC007')), {Dmg.byCode('DMG009')});
    expect(speciesResistances(species('SPC009'), option: 'chthonic'), {Dmg.byCode('DMG007')});
    expect(speciesResistances(species('SPC010')), isEmpty);
  });
}
