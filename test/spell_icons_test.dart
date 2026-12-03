// Controlla le icone degli incantesimi: 391 file, nomi = ID (CAN001–CAN034,
// SPL001–SPL357, senza buchi) e percorso costruito da spellIconAsset.
import 'dart:io';
import 'package:atlaslantern_flutter/core/widgets/icons/spell_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final names = Directory(spellIconsFolder)
      .listSync()
      .map((f) => f.uri.pathSegments.last)
      .toSet();

  String id(String prefix, int n) => '$prefix${n.toString().padLeft(3, '0')}.png';

  test('ci sono tutte le 391 icone, senza buchi', () {
    expect(names.length, 391);
    for (var i = 1; i <= 34; i++) {
      expect(names, contains(id('CAN', i)));
    }
    for (var i = 1; i <= 357; i++) {
      expect(names, contains(id('SPL', i)));
    }
  });

  test('il percorso arriva dall\'ID (anche scritto in minuscolo)', () {
    expect(spellIconAsset('spl001'), 'assets/icons/spells/SPL001.png');
    expect(File(spellIconAsset('CAN001')).existsSync(), isTrue);
  });
}
