// Talenti SRD 5.2.1 (24/12/2026): 17 voci come l'SRD (4 Origini, 2 Generali, 4 Stile di
// combattimento, 7 Doni epici), dati di categoria, prerequisito, ripetibile e aumento,
// icone scure e chiare, voci da approvare (solo Revisione, mai agli ospiti) e righe della scheda.
// Se fallisce: tool/compendium/source/feats/ e dart run tool/build_compendium.dart.
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../rules/fondamenta_helpers.dart';
import '../equipment/equipment_helpers.dart';

void main() {
  final feats = packEntries('feats_srd.json', 'feat');
  final rules = packEntries('rules_srd.json', 'rule').where((e) => ['REG051', 'REG052', 'REG053'].contains(e.id)).toList();

  test('17 talenti come l\'SRD, per categoria, nella categoria Talenti', () {
    int n(String c) => feats.where((e) => e.data['category'] == c).length;
    expect(feats.length, 17);
    expect([n('origin'), n('general'), n('fightingStyle'), n('epicBoon')], [4, 2, 4, 7]);
    expect(feats.every((e) => CompendiumCategory.of(e) == CompendiumCategory.feats), isTrue);
    expect(feats.map((e) => e.name['it']).toSet().length, 17);
    expectFolderSource('feats', feats);
  });

  test('dati: ripetibili, prerequisiti, aumenti, testi IT ed EN, icone scure e chiare', () {
    final byId = {for (final e in feats) e.id: e};
    expect({for (final e in feats) if (e.data['repeatable'] == true) e.id}, {'TLN001', 'TLN009', 'TLN048'});
    expect(byId['TLN048']!.data['repeatRule'], 'differentSpellList');
    expect(feats.where((e) => e.data['category'] == 'epicBoon').every((e) => (e.data['prerequisite'] as Map)['level'] == 19), isTrue);
    expect(feats.where((e) => e.data['category'] == 'origin').every((e) => e.data['prerequisite'] == null), isTrue);
    expect(feats.where((e) => e.data['category'] == 'epicBoon').every((e) => (e.data['abilityIncrease'] as Map)['max'] == 30), isTrue);
    for (final e in feats) {
      expect(e.text['it'], isNotEmpty, reason: e.id);
      expect(e.text['en'], isNotEmpty, reason: e.id);
      for (final light in [false, true]) {
        expect(File(itemIconAsset(e.id, light: light)).existsSync(), isTrue, reason: '${e.id} light=$light');
      }
    }
  });

  // Approvate dal proprietario il 24/12/2026 (con le regole REG051-055).
  test('approvate il 24/12/2026: le vede anche un ospite', () async {
    expectAllApproved([...feats, ...rules]);
    expect(rules.length, 3);
    final guest = await guestIds();
    expect(guest.where((id) => id.startsWith('TLN')).length, 17);
    expect(guest.containsAll({'REG051', 'REG052', 'REG053'}), isTrue);
  });

  test('scheda: categoria, prerequisito, ripetibile e aumento', () async {
    final l10n = await l10nFor('it');
    const f = AtlasFormats(RegionalSettings(), 'it');
    Map<String, String> facts(String id) => {for (final (k, v) in entryFacts(l10n, feats.firstWhere((e) => e.id == id), f)) k: v};
    expect(facts('TLN052'), {
      'Categoria': 'Talento Generale',
      'Prerequisito': '4º livello o superiore, Forza / Destrezza 13 o superiore',
      'Ripetibile': 'No',
      'Aumento di caratteristica': 'Forza / Destrezza: +1, fino a 20',
    });
    expect(facts('TLN009')['Aumento di caratteristica'], '+2 a una o +1 a due, fino a 20');
    expect(facts('TLN038')['Aumento di caratteristica'], 'una a scelta: +1, fino a 30');
    expect(facts('TLN075')['Prerequisito'], 'privilegio Stile di combattimento');
    expect(facts('TLN005'), {'Categoria': 'Talento Origini', 'Prerequisito': 'Nessuno', 'Ripetibile': 'No'});
  });
}
