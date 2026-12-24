// REG064: Robustezza nanica, +1 punto ferita massimo per livello.
// Se fallisce: lib/rules/specie/reg064_robustezza_nanica.dart o i dati del Nano (SPC007).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'specie_helpers.dart';

void main() {
  test('Nano: +1 al 1º, +5 al 5º, +20 al 20º; le altre specie +0', () {
    expect(speciesHpBonus(species('SPC007'), 1), 1);
    expect(speciesHpBonus(species('SPC007'), 5), 5);
    expect(speciesHpBonus(species('SPC007'), 20), 20);
    expect(speciesHpBonus(species('SPC003'), 5), 0);
    expect(() => speciesHpBonus(species('SPC007'), 21), throwsRangeError);
  });
}
