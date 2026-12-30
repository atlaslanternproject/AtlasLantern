// REG070 — Equipaggiamento iniziale della classe: pacchetti A/B/C, voci a scelta (SRD 5.2.1 p. 20).
import 'dart:convert';
import 'dart:io';

import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _entry(String file, String id) => ((jsonDecode(File('assets/compendium/$file').readAsStringSync())
        as Map)['entries'] as List)
    .cast<Map<String, Object?>>()
    .firstWhere((e) => e['id'] == id)['data'] as Map<String, Object?>;

Map<String, Map<String, Object?>> _tools() => {
      for (final e in ((jsonDecode(File('assets/compendium/tools_srd.json').readAsStringSync()) as Map)['entries'] as List)
          .cast<Map<String, Object?>>())
        e['id'] as String: e['data'] as Map<String, Object?>,
    };

void main() {
  test('Barbaro: A con oggetti e 15 mo, B con 75 mo', () {
    final d = _entry('classes_srd.json', 'CLS001');
    expect(classEquipmentOptions(d), ['a', 'b']);
    expect(classEquipmentGp(d, 'a'), 15);
    expect(classEquipmentGp(d, 'b'), 75);
    final a = classEquipment(d, 'a')!;
    expect([for (final l in a) (l.id, l.count)], [('WPN016', 1), ('WPN001', 4), ('OBJ031', 1)]);
    expect(classEquipment(d, 'b'), isEmpty);
    expect(classEquipment(d, 'z'), isNull);
  });

  test('Guerriero: tre pacchetti', () {
    expect(classEquipmentOptions(_entry('classes_srd.json', 'CLS005')), ['a', 'b', 'c']);
  });

  test('Bardo: lo strumento musicale si sceglie fra gli strumenti della categoria', () {
    final d = _entry('classes_srd.json', 'CLS002');
    final tools = _tools();
    final choices = classEquipmentChoices(d, 'a', tools);
    expect(choices, hasLength(1));
    expect(choices.single, contains('TLS032'));
    expect(choices.single, isNot(contains('TLS019')));
    expect(classEquipment(d, 'a', tools: tools), isNull);
    expect(classEquipment(d, 'a', picks: ['TLS019'], tools: tools), isNull);
    expect(classEquipment(d, 'a', picks: ['TLS032'], tools: tools)!.map((l) => l.id), contains('TLS032'));
  });

  test('Monaco: strumento da artigiano o musicale', () {
    final c = classEquipmentChoices(_entry('classes_srd.json', 'CLS008'), 'a', _tools()).single;
    expect(c, containsAll(['TLS001', 'TLS032']));
    expect(c, isNot(contains('TLS019')));
  });

  test('Chierico: simbolo sacro fra tre codici; Mago: libro senza scheda con il nome', () {
    final cleric = _entry('classes_srd.json', 'CLS003');
    expect(classEquipmentChoices(cleric, 'a', const {}), [
      ['OBJ082', 'OBJ083', 'OBJ084'],
    ]);
    final book = classEquipment(_entry('classes_srd.json', 'CLS007'), 'a')!.firstWhere((l) => l.id == null);
    expect(book.name['it'], 'Libro degli incantesimi');
  });
}
