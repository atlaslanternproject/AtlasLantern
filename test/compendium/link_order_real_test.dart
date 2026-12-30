// Ordine dei collegamenti con i pacchetti veri (30/12/2026): i collegamenti attesi non cambiano
// se i pacchetti arrivano mescolati; scurovisione → regola REG108 (non l'incantesimo SPL115),
// indebolimento → condizione CND007. Prova nel browser: link_order_test.dart (voci finte).
// Se fallisce: lib/compendium/domain/text_links.dart, link_words.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/completeness.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final all = <CompendiumEntry>[
    for (final n in bundledPacks)
      ...CompendiumPack.fromJson(jsonDecode(File('assets/compendium/${n}_srd.json').readAsStringSync()) as Map<String, Object?>).entries,
  ];
  final byId = {for (final e in all) e.id: e};

  test('pacchetti mescolati: stessi collegamenti attesi', () {
    String norm(Map<String, Set<String>> m) => ([for (final k in m.keys) '$k=${(m[k]!.toList()..sort()).join('+')}']..sort()).join(' ');
    final base = norm(expectedLinksOf(all));
    for (final seed in [1, 2, 3]) {
      expect(norm(expectedLinksOf([...all]..shuffle(Random(seed)))), base, reason: 'seme $seed');
    }
  });

  test('omonimi giusti nei links: scurovisione e indebolimento', () {
    for (final id in ['SPC002', 'SPC003', 'SPC004', 'SPC007', 'SPC008', 'SPC009', 'REG060']) {
      expect(byId[id]!.links, contains('REG108'), reason: id);
      expect(byId[id]!.links, isNot(contains('SPL115')), reason: id);
    }
    for (final id in ['REG105', 'REG136']) {
      expect(byId[id]!.links, contains('CND007'), reason: id);
    }
  });
}
