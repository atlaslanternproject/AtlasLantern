// REG062: usi dei tratti (bonus di competenza o uno) e recupero con il riposo, con REG033.
// Se fallisce: lib/rules/specie/reg062_usi_tratti.dart o i dati delle specie.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'specie_helpers.dart';

void main() {
  test('Scarica di adrenalina: 3 usi al 5º livello, tornano anche con il riposo breve', () {
    final rush = species('SPC008').trait('adrenalineRush')!.uses;
    expect(speciesMaxUses(rush, 1), 2);
    final c = speciesCharges(rush, 5)!;
    expect(c.max, 3);
    expect(c.spend().spend().after(RechargeEvent.shortRest).current, 3);
  });

  test('Resistenza implacabile e Volo draconico: una volta, solo il riposo lungo', () {
    for (final (id, code) in [('SPC008', 'relentlessEndurance'), ('SPC002', 'draconicFlight')]) {
      final c = speciesCharges(species(id).trait(code)!.uses, 17)!;
      expect(c.max, 1, reason: code);
      expect(c.spend().after(RechargeEvent.shortRest).current, 0, reason: code);
      expect(c.spend().after(RechargeEvent.longRest).current, 1, reason: code);
    }
  });

  test('Gnomo delle foreste: parlare con gli animali pari al bonus di competenza; tratti senza usi', () {
    final forest = species('SPC004').option('forestGnome')!.uses;
    expect(speciesMaxUses(forest, 9), 4);
    expect(speciesCharges(species('SPC006').trait('luck')!.uses, 1), isNull, reason: 'Fortuna non ha usi');
    expect(speciesSpellAtWill('CAN016'), isTrue);
    expect(speciesSpellAtWill('SPL034'), isFalse);
  });
}
