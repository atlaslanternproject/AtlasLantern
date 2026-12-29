// Tabelle nel testo delle voci (24/12/2026): divisione in paragrafi e tabelle, controllo
// della struttura su TUTTI i pacchetti dell'app, stessa forma in italiano e in inglese, e le
// 8 tabelle ricomposte (SPL103, 233, 262, 313, 321, 322, 328, 348).
// Se fallisce: domain/text_blocks.dart o il testo della voce in tool/compendium/source/.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/text_blocks.dart';
import 'package:flutter_test/flutter_test.dart';

List<CompendiumEntry> _entries() {
  final m = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;
  return [
    for (final v in m.values)
      ...CompendiumPack.fromJson(jsonDecode(File('assets/compendium/${(v as Map)['file']}').readAsStringSync()) as Map<String, Object?>)
          .entries,
  ];
}

List<TextTable> _tables(String? t) => t == null ? [] : parseTextBlocks(t).whereType<TextTable>().toList();

void main() {
  test('divide paragrafi e tabelle; titolo sopra; grassetto nelle celle', () {
    const t = 'Testo.\n\n**Titolo**\n\n| **A** | **B** |\n| --- | --- |\n| 1 | **x** |\n\nDopo.';
    final b = parseTextBlocks(t);
    expect(b.length, 3);
    expect((b[0] as TextParagraph).text, 'Testo.\n\n**Titolo**', reason: 'il titolo resta sopra la tabella');
    expect((b[2] as TextParagraph).text, 'Dopo.');
    final tab = b[1] as TextTable;
    expect(tab.header, ['A', 'B']);
    expect(tab.rows, [['1', '**x**']]);
    expect(tableProblems(t), isEmpty);
  });

  test('segnala separatore mancante e righe di lunghezza diversa', () {
    expect(tableProblems('| A | B |\n| 1 | 2 |'), isNotEmpty);
    final p = tableProblems('| A | B |\n| --- | --- |\n| 1 |\n| 1 | 2 | 3 |');
    expect(p.length, 2);
    expect(p.first, contains('1 celle invece di 2'));
  });

  test('tutti i pacchetti: nessuna tabella in disordine, IT ed EN con la stessa forma', () {
    final withTables = <String>[];
    for (final e in _entries()) {
      for (final t in [...e.text.values, ...e.higherLevels.values]) {
        expect(tableProblems(t), isEmpty, reason: e.id);
      }
      final it = _tables(e.text['it']), en = _tables(e.text['en']);
      if (it.isEmpty && en.isEmpty) continue;
      withTables.add(e.id);
      if (e.text['it'] == null) continue;
      expect(it.length, en.length, reason: '${e.id}: numero di tabelle');
      for (var i = 0; i < it.length; i++) {
        expect(it[i].header.length, en[i].header.length, reason: '${e.id} tabella ${i + 1}: colonne');
        expect(it[i].rows.length, en[i].rows.length, reason: '${e.id} tabella ${i + 1}: righe');
      }
    }
    expect(withTables.toSet(), {
      'SPC002', 'SPC003', 'SPC009', 'SPL103', 'SPL185', 'SPL233', 'SPL254', //
      'SPL262', 'SPL313', 'SPL321', 'SPL322', 'SPL328', 'SPL348', //
      'CLS004', 'CLS011', // Druido: Forme bestiali; Stregone: Creare slot incantesimo
      'SCL003', 'SCL004', 'SCL009', 'SCL011', 'SCL012', // incantesimi di sottoclasse, Interdizione della Natura
      // Tabelle dell'equipaggiamento (29/12/2026, Parte 3).
      'EQT001', 'EQT002', 'EQT003', 'EQT004', 'EQT005', 'EQT006', 'EQT007', 'EQT010',
    });
  });

  test('le tabelle ricomposte come nell\'SRD 5.2.1', () {
    final by = {for (final e in _entries()) e.id: e};
    for (final lang in ['it', 'en']) {
      final tele = _tables(by['SPL322']!.text[lang]);
      expect(tele.single.header.length, 5, reason: 'Teletrasporto: 5 colonne');
      expect(tele.single.rows.length, 6);
      expect(_tables(by['SPL262']!.text[lang]).length, 2, reason: 'Scrutare: 2 tabelle');
      expect([for (final t in _tables(by['SPL328']!.text[lang])) t.rows.length], [5, 6, 5], reason: 'Precipitazioni, Temperatura, Vento');
      expect(_tables(by['SPL348']!.text[lang]).single.rows.length, 7, reason: 'Muro prismatico: 7 strati');
      expect(_tables(by['SPL321']!.text[lang]).single.rows.length, 8, reason: 'Spruzzo prismatico: 8 raggi');
    }
    expect(_tables(by['SPL322']!.text['it']).single.header, ['Familiarità', 'Errore', 'Area simile', 'Fuori bersaglio', 'Sul bersaglio']);
    expect(_tables(by['SPL322']!.text['en']).single.header, ['Familiarity', 'Mishap', 'Similar Area', 'Off Target', 'On Target']);
    expect(by['SPL322']!.text['it'], contains('| Visto occasionalmente |'));
    expect(by['SPL322']!.text['it'], contains('**Risultato del teletrasporto**\n\n|'));
  });
}
