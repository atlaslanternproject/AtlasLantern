// Armature e scudo SRD 5.2.1 (23/12/2026): 13 voci, conteggio con la tabella SRD, CA, Forza,
// Furtività, tempi, revisione, ospiti e scheda. Se fallisce: tool/compendium/source/armor/.
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../rules/fondamenta_helpers.dart';
import 'equipment_helpers.dart';

void main() {
  final armor = packEntries('armor_srd.json', 'armor');
  final byId = {for (final e in armor) e.id: e};

  test('tabella SRD: 3 leggere, 5 medie, 4 pesanti, 1 scudo (ARM001-013)', () {
    expect(armor.map((e) => e.id), [for (var i = 1; i <= 13; i++) 'ARM${'$i'.padLeft(3, '0')}']);
    int count(String c) => armor.where((e) => e.data['armorCategory'] == c).length;
    expect([count('light'), count('medium'), count('heavy'), count('shield')], [3, 5, 4, 1]);
    expectFolderSource('armor', armor);
  });

  test('ogni armatura: categoria armor, prezzo, peso, tempi uguali a REG050', () {
    for (final e in armor) {
      final d = e.data;
      expect(isInventoryItem(e), isTrue);
      expect(d['category'], 'armor');
      final t = armorDonDoffMinutes(ArmorCategory.values.byName(d['armorCategory'] as String));
      expect([d['donMinutes'], d['doffMinutes']], [t.don, t.doff], reason: e.id);
      expect(d['priceCp'], isA<int>());
      if (d['armorCategory'] == 'medium') expect(d['dexMax'], 2, reason: e.id);
      if (d['armorCategory'] == 'heavy') expect(d['addDex'], isFalse, reason: e.id);
    }
  });

  test('valori SRD (non il vecchio database): cuoio senza svantaggio, piastre For 15, scudo +2', () {
    expect(byId['ARM002']!.data['stealthDisadvantage'], isFalse);
    expect(byId['ARM001']!.data['stealthDisadvantage'], isTrue);
    expect(byId['ARM012']!.data, containsPair('strengthMin', 15));
    expect(byId['ARM012']!.data, containsPair('priceCp', 150000));
    expect(byId['ARM010']!.data, containsPair('strengthMin', 13));
    expect(byId['ARM013']!.data['acBonus'], 2);
    expect(byId['ARM003']!.name, {'it': 'Armatura di cuoio borchiato', 'en': 'Studded Leather Armor'});
  });

  test('CA dai dati del compendio con REG046', () {
    ArmorAc ac(String id) {
      final d = byId[id]!.data;
      return ArmorAc(base: d['acBase'] as int, addDex: d['addDex'] as bool, dexMax: d['dexMax'] as int?);
    }
    expect(armorClass(dexMod: 3, armor: ac('ARM005'), shieldBonus: byId['ARM013']!.data['acBonus'] as int).value, 17);
    expect(armorClass(dexMod: 3, armor: ac('ARM012')).value, 18);
  });

  test('strumenti: fabbro (medie tranne pelle, pesanti), conciatore e tessitore collegati', () {
    final tools = {for (final t in packEntries('tools_srd.json', 'tool')) t.id: ((t.data['crafts'] as List?) ?? const []).cast<String>()};
    expect(tools['TLS007']!.where((c) => c.startsWith('ARM')).toSet(),
        {'ARM005', 'ARM006', 'ARM007', 'ARM008', 'ARM009', 'ARM010', 'ARM011', 'ARM012'});
    expect(tools['TLS006']!.where((c) => c.startsWith('ARM')).toSet(), {'ARM002', 'ARM003', 'ARM004'});
    expect(tools['TLS015']!.where((c) => c.startsWith('ARM')).toSet(), {'ARM001'});
  });

  test('tutte approvate e visibili anche a un ospite', () async {
    expectAllApproved(armor);
    expect((await guestIds()).where((id) => id.startsWith('ARM')).length, 13);
  });

  test('scheda: tipo, CA, Forza, Furtività, tempi', () async {
    final l10n = await l10nFor('it');
    Map<String, String> facts(String id) => {
      for (final (k, v) in entryFacts(l10n, byId[id]!, const AtlasFormats(RegionalSettings(), 'it'))) k: v,
    };
    final half = facts('ARM008');
    expect(half['Tipo di armatura'], 'Armatura media');
    expect(half['Classe Armatura (CA)'], '15 + modificatore di Des (max 2)');
    expect(half['Furtività'], 'Svantaggio');
    expect(half['Indossare'], '5 minuti');
    expect(half['Togliere'], '1 minuto');
    final plate = facts('ARM012');
    expect(plate['Classe Armatura (CA)'], '18');
    expect(plate['Forza richiesta'], '15');
    final shield = facts('ARM013');
    expect(shield['Classe Armatura (CA)'], '+2');
    expect(shield['Indossare'], 'azione Utilizzo');
  });
}
