// Armi SRD 5.2.1 (23/12/2026): 38 armi, 10 proprietà, 8 padronanze; conteggi con la tabella
// SRD, dati, collegamenti, revisione, ospiti e scheda. Se fallisce: tool/compendium/source/weapons/.
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../rules/fondamenta_helpers.dart';
import 'equipment_helpers.dart';

void main() {
  final weapons = packEntries('weapons_srd.json', 'weapon');
  final props = packEntries('weapons_srd.json', 'weapon_property');
  final mastery = packEntries('weapons_srd.json', 'weapon_mastery');
  final all = {
    for (final p in ['objects_srd.json', 'weapons_srd.json', 'rules_srd.json']) ...packIds(p),
  };

  test('tabella SRD: 10 + 4 semplici, 18 + 6 da guerra; 10 proprietà; 8 padronanze', () {
    int count(String c, String k) =>
        weapons.where((w) => w.data['weaponCategory'] == c && w.data['attackKind'] == k).length;
    expect(weapons.map((e) => e.id), [for (var i = 1; i <= 38; i++) 'WPN${'$i'.padLeft(3, '0')}']);
    expect([count('simple', 'melee'), count('simple', 'ranged'), count('martial', 'melee'), count('martial', 'ranged')],
        [10, 4, 18, 6]);
    expect(props.length, 10);
    expect(mastery.length, 8);
    expectFolderSource('weapons', [...weapons, ...props, ...mastery]);
  });

  test('ogni arma: danni, proprietà e padronanza collegate, prezzo, peso; testi solo per proprietà e padronanze', () {
    final propIds = {for (final p in props) p.id};
    final mastIds = {for (final m in mastery) m.id};
    for (final w in weapons) {
      final d = w.data;
      expect(isInventoryItem(w), isTrue);
      expect(d['category'], 'weapon');
      expect((d['damage'] as Map)['dice'], matches(RegExp(r'^(\d+d\d+|1)$')), reason: w.id);
      expect(['DMG002', 'DMG008', 'DMG012'], contains((d['damage'] as Map)['type']), reason: w.id);
      expect(propIds.containsAll((d['properties'] as List).cast<String>()), isTrue, reason: w.id);
      expect(mastIds, contains(d['mastery']), reason: w.id);
      for (final l in w.links) {
        expect(all, contains(l), reason: '${w.id} → $l');
      }
      // Munizioni e lancio hanno sempre la gittata (e la proprietà Gittata).
      final p = (d['properties'] as List).cast<String>();
      if (p.contains('WPP001') || p.contains('WPP008')) {
        expect(d['range'], isA<Map>(), reason: w.id);
        expect(p, contains('WPP006'), reason: w.id);
      }
      expect(p.contains('WPP001'), d['ammo'] != null, reason: w.id);
    }
    for (final e in [...props, ...mastery]) {
      expect(e.text['it'], isNotEmpty, reason: e.id);
      expect(e.text['en'], isNotEmpty, reason: e.id);
    }
  });

  test('valori SRD: Spada lunga, Arco lungo, Cerbottana, Lancia da cavaliere', () {
    final byId = {for (final e in weapons) e.id: e};
    final sword = byId['WPN028']!;
    expect(sword.name, {'it': 'Spada lunga', 'en': 'Longsword'});
    expect(sword.data['damage'], {'dice': '1d8', 'type': 'DMG012'});
    expect(sword.data['versatile'], '1d10');
    expect(sword.data['mastery'], 'WPM005'); // Fiaccare / Sap
    expect(sword.data, containsPair('priceCp', 1500));
    expect(sword.data, containsPair('weightLb', 3));
    final bow = byId['WPN033']!;
    expect(bow.data['range'], {'normalFt': 150, 'longFt': 600});
    expect(bow.data['ammo'], 'OBJ058');
    expect(byId['WPN036']!.data['damage'], {'dice': '1', 'type': 'DMG008'});
    expect(byId['WPN036']!.data['ammo'], 'OBJ062');
    expect(byId['WPN020']!.data['twoHandedUnlessMounted'], isTrue);
    expect(byId['WPN014']!.data['ammo'], 'OBJ061'); // fionda: proiettili da fionda
    expect(byId['WPN037']!.data['ammo'], 'OBJ060'); // moschetto: proiettili per armi da fuoco
  });

  test('strumenti: il fabbro fabbrica le armi da mischia tranne randello, randello pesante, bastone e frusta', () {
    final smith = packEntries('tools_srd.json', 'tool').firstWhere((t) => t.id == 'TLS007');
    final crafts = (smith.data['crafts'] as List).cast<String>();
    final melee = weapons.where((w) => w.data['attackKind'] == 'melee').map((w) => w.id).toSet();
    expect(crafts.where(melee.contains).toSet(), melee.difference({'WPN010', 'WPN009', 'WPN002', 'WPN019'}));
    final carver = packEntries('tools_srd.json', 'tool').firstWhere((t) => t.id == 'TLS010');
    final ranged = weapons.where((w) => w.data['attackKind'] == 'ranged').map((w) => w.id).toSet();
    expect((carver.data['crafts'] as List).where(ranged.contains).toSet(), ranged.difference({'WPN038', 'WPN037', 'WPN014'}));
  });

  test('tutte approvate (anche REG038-050) e visibili anche a un ospite', () async {
    expectAllApproved([...weapons, ...props, ...mastery]);
    // Solo REG038-050: le regole dopo la 50 (talenti, background) sono di altre tappe.
    expectAllApproved(packEntries('rules_srd.json', 'rule').where((r) {
      final n = int.parse(r.id.substring(3));
      return n >= 38 && n <= 50;
    }).toList());
    final guest = await guestIds();
    expect(guest.where((id) => id.startsWith('WP')).length, 56);
    expect(guest.containsAll([for (var i = 38; i <= 50; i++) 'REG0$i']), isTrue);
  });

  test('scelte confermate (DA-CONFERMARE 42): Cerbottana 7,5 m, Spinta fino a 3 m, una munizione, Fiaccare', () async {
    final l10n = await l10nFor('it');
    final blowgun = weapons.firstWhere((w) => w.id == 'WPN036');
    final m = {for (final (k, v) in entryFacts(l10n, blowgun, const AtlasFormats(RegionalSettings(), 'it'))) k: v};
    expect(m['Gittata'], '7,5 m (lunga 30 m)'); // dai piedi (25/100), non il 7/30 della tabella italiana
    expect(pushDistanceFt(CreatureSize.medium), 10); // "fino a" 10 piedi = 3 m
    expect(ammunitionAfter(20, 1), 19); // un pezzo per attacco
    expect(grazeDamage(0), 0);
    expect(mastery.firstWhere((e) => e.id == 'WPM005').name['it'], 'Fiaccare');
  });

  test('scheda: tipo, danni, proprietà, gittata in metri, munizioni, padronanza', () async {
    final l10n = await l10nFor('it');
    final names = {
      for (final e in [...props, ...mastery, ...packEntries('rules_srd.json', 'damage_type'), ...packEntries('objects_srd.json', 'item')])
        e.id: e.name['it']!,
    };
    final rows = entryFacts(l10n, weapons.firstWhere((w) => w.id == 'WPN011'), const AtlasFormats(RegionalSettings(), 'it'),
        nameOf: (id) => names[id]);
    final m = {for (final (k, v) in rows) k: v};
    expect(m['Tipo di arma'], 'Arma a distanza semplice');
    expect(m['Danni'], '1d6 (Perforante)');
    expect(m['Proprietà'], 'Munizioni, Gittata, A due mani');
    expect(m['Gittata'], '24 m (lunga 96 m)');
    expect(m['Munizioni'], 'Frecce');
    expect(m['Padronanza'], 'Vessazione');
  });
}
