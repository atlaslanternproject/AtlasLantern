// REG060: taglia (anche a scelta), velocità e scurovisione, con le scelte interne.
// Se fallisce: lib/rules/specie/reg060_taglia_velocita.dart o i dati in tool/compendium/source/species/.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'specie_helpers.dart';

void main() {
  test('taglia: una sola per il Nano, a scelta per Umano e Tiefling', () {
    expect(speciesSizeIsChoice(species('SPC007')), isFalse);
    expect(speciesSize(species('SPC007')), CreatureSize.medium);
    expect(speciesSize(species('SPC006')), CreatureSize.small);
    for (final id in ['SPC009', 'SPC010']) {
      expect(speciesSizeIsChoice(species(id)), isTrue, reason: id);
      expect(speciesSize(species(id)), isNull, reason: 'manca la scelta');
      expect(speciesSize(species(id), chosen: CreatureSize.small), CreatureSize.small);
      expect(speciesSize(species(id), chosen: CreatureSize.large), isNull, reason: 'non ammessa');
    }
  });

  test('velocità: 30 piedi, Goliath 35, Elfo dei boschi 35, Forma Grande +10', () {
    expect(speciesSpeed(species('SPC003')), 30);
    expect(speciesSpeed(species('SPC003'), option: 'woodElf'), 35);
    expect(speciesSpeed(species('SPC003'), option: 'drow'), 30);
    expect(speciesSpeed(species('SPC005')), 35);
    expect(speciesSpeed(species('SPC005'), largeForm: true), 45);
  });

  test('scurovisione: 60 piedi, Nano e Orco 120, Drow 120, Halfling e Umano nessuna', () {
    expect(speciesDarkvision(species('SPC003')), 60);
    expect(speciesDarkvision(species('SPC003'), option: 'drow'), 120);
    expect(speciesDarkvision(species('SPC007')), 120);
    expect(speciesDarkvision(species('SPC008')), 120);
    expect(speciesDarkvision(species('SPC006')), isNull);
    expect(speciesDarkvision(species('SPC010')), isNull);
  });
}
