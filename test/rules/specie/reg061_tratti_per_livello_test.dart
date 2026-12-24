// REG061: tratti che arrivano più avanti e incantesimi di lignaggio/retaggio per livello.
// Se fallisce: lib/rules/specie/reg061_tratti_per_livello.dart o i dati delle specie.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'specie_helpers.dart';

void main() {
  test('Volo draconico e Forma Grande dal 5º livello', () {
    List<String> codes(String id, int level) => [for (final t in speciesTraitsAt(species(id), level)) t.code];
    expect(codes('SPC002', 4), isNot(contains('draconicFlight')));
    expect(codes('SPC002', 5), contains('draconicFlight'));
    expect(codes('SPC005', 5), contains('largeForm'));
    expect([for (final t in speciesLaterTraits(species('SPC005'))) t.code], ['largeForm']);
    expect(() => speciesTraitsAt(species('SPC002'), 0), throwsRangeError);
  });

  test('Drow: luci danzanti al 1º, luminescenza al 3º, oscurità al 5º', () {
    final elf = species('SPC003');
    expect(speciesSpellsAt(elf, 1, option: 'drow'), ['CAN016']);
    expect(speciesSpellsAt(elf, 4, option: 'drow'), ['CAN016', 'SPL034']);
    expect(speciesSpellsAt(elf, 5, option: 'drow'), ['CAN016', 'SPL034', 'SPL097']);
    expect(speciesSpellsAt(elf, 5), isEmpty, reason: 'senza lignaggio nessun incantesimo');
  });

  test('Tiefling infernale: taumaturgia sempre, poi dardo di fuoco, intimorire infernale, oscurità', () {
    expect(speciesSpellsAt(species('SPC009'), 5, option: 'infernal'), ['CAN033', 'CAN005', 'SPL032', 'SPL097']);
    expect(speciesSpellAbilityAllowed(species('SPC009'), 'AST006'), isTrue);
    expect(speciesSpellAbilityAllowed(species('SPC009'), 'AST001'), isFalse, reason: 'mai la Forza');
  });
}
