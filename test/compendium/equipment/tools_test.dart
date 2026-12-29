// Strumenti SRD 5.2.1 (23/12/2026): voci, conteggio con le tabelle SRD, dati, collegamenti,
// revisione e ospiti. Se fallisce: tool/compendium/source/tools/ (poi build_compendium).
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../rules/fondamenta_helpers.dart';
import 'equipment_helpers.dart';

void main() {
  final tools = packEntries('tools_srd.json', 'tool');
  final objects = {for (final e in packEntries('objects_srd.json', 'item')) e.id};

  test('37 voci TLS001-037: 17 da artigiano + 8 altri strumenti (Gioco 4 varianti, Strumento musicale 10)', () {
    expect(tools.map((e) => e.id).toList(), [for (var i = 1; i <= 37; i++) 'TLS${'$i'.padLeft(3, '0')}']);
    expect(tools.where((e) => e.data['toolKind'] == 'artisan').length, 17);
    final other = tools.where((e) => e.data['toolKind'] == 'other').toList();
    expect(other.where((e) => e.data['variantOf'] == null).length, 6);
    expect(other.where((e) => e.data['variantOf'] == 'gaming_set').length, 4);
    expect(other.where((e) => e.data['variantOf'] == 'musical_instrument').length, 10);
    expectFolderSource('tools', tools);
  });

  test('ogni strumento: categoria tool, caratteristica, CD nel testo IT ed EN, prezzo, peso, icona', () {
    for (final e in tools) {
      expect(e.data['category'], 'tool', reason: e.id);
      expect(isInventoryItem(e), isTrue);
      expect(e.data['ability'], matches(RegExp(r'^AST00[1-6]$')), reason: e.id);
      final dcs = (e.data['utilizeDc'] as List).cast<int>();
      expect(dcs, isNotEmpty, reason: e.id);
      for (final dc in dcs) {
        expect(e.text['it'], contains('CD $dc'), reason: e.id);
        expect(e.text['en'], contains('DC $dc'), reason: e.id);
      }
      expect(e.data['priceCp'], isA<int>(), reason: e.id);
      expect(e.data['weightLb'], isA<num>(), reason: e.id);
    }
  });

  test('valori SRD: scorte da alchimista, arnesi da scasso, liuto, dadi', () {
    final byId = {for (final e in tools) e.id: e};
    expect(byId['TLS001']!.data, containsPair('priceCp', 5000));
    expect(byId['TLS001']!.data, containsPair('weightLb', 8));
    expect(byId['TLS001']!.data['utilizeDc'], [15, 15]);
    expect(byId['TLS019']!.name['it'], 'Arnesi da scasso');
    expect(byId['TLS019']!.data['ability'], 'AST002');
    expect(byId['TLS032']!.name, {'it': 'Strumento musicale, liuto', 'en': 'Musical Instrument, Lute'});
    expect(byId['TLS032']!.data, containsPair('priceCp', 3500));
    expect(byId['TLS021']!.data, containsPair('priceCp', 10));
    expect(byId['TLS021']!.data, containsPair('weightLb', 0));
  });

  test('cosa si fabbrica: solo voci che esistono, nessun doppione', () {
    final known = {...objects, ...tools.map((e) => e.id), for (final p in ['weapons_srd.json', 'armor_srd.json']) ...packIds(p)};
    for (final e in tools) {
      final crafts = ((e.data['crafts'] as List?) ?? const []).cast<String>();
      expect(crafts.toSet().length, crafts.length, reason: e.id);
      for (final c in crafts) {
        expect(known, contains(c), reason: '${e.id} → $c');
      }
      // 29/12/2026 (Parte 7): prima ciò che si fabbrica, poi i nomi trovati nel testo.
      expect(e.links.take(crafts.length), crafts, reason: e.id);
    }
    // Calligrafo: inchiostro + pergamene magiche (trucchetto e 1° livello).
    expect(tools.firstWhere((e) => e.id == 'TLS003').data['crafts'], containsAll(['OBJ068', 'OBJ069']));
  });

  test('tutte approvate e visibili anche a un ospite', () async {
    expectAllApproved(tools);
    final guest = await guestIds();
    expect(guest.where((id) => id.startsWith('TLS')).length, 37);
  });

  test('scheda: tipo, caratteristica, CD, creazione con i nomi collegati', () async {
    final l10n = await l10nFor('it');
    final e = tools.firstWhere((t) => t.id == 'TLS002');
    final rows = entryFacts(l10n, e, const AtlasFormats(RegionalSettings(), 'it'),
        nameOf: (id) => id == 'OBJ007' ? 'Antitossina' : null);
    final m = {for (final (k, v) in rows) k: v};
    expect(m['Tipo di strumento'], 'Strumento da artigiano');
    expect(m['Caratteristica'], 'Intelligenza');
    expect(m['CD di Utilizzo'], '15, 10');
    expect(m['Creazione'], 'Antitossina');
    expect(m['Peso'], '4,5 kg');
  });
}
