// Ogni voce dei pacchetti del compendio ha la sua icona, scura e chiara (08/12/2026):
// condizioni e fondamenta → assets/models/items(_light)/CNDxxx.png…; incantesimi → assets/icons/spells(_light);
// tipi di danno → simbolo disegnato (test/damage_colors_test.dart); lingue → icona unica LNG000 (23/12/2026).
// Il percorso viene da item_icon.dart / spell_icon.dart (stessa regola di EntryIcon).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/spell_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final pack in ['conditions_srd', 'rules_srd', 'spells_srd']) {
    test('$pack: ogni voce ha l\'icona scura e chiara', () {
      final entries = (jsonDecode(File('assets/compendium/$pack.json').readAsStringSync())['entries'] as List)
          .cast<Map<String, dynamic>>();
      expect(entries, isNotEmpty);
      for (final e in entries) {
        final id = e['id'] as String;
        if (e['type'] == 'damage_type' || e['type'] == 'rule') continue; // simbolo disegnato / icona del libro
        for (final light in [false, true]) {
          final path = e['type'] == 'spell' ? spellIconAsset(id, light: light) : itemIconAsset(id, light: light);
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
    });
  }

  testWidgets('lingue: tutte e 19 usano l\'icona unica LNG000, scura e chiara', (tester) async {
    for (final light in [false, true]) {
      expect(File(itemIconAsset(languageIconId, light: light)).existsSync(), isTrue);
    }
    final entries = (jsonDecode(File('assets/compendium/languages_srd.json').readAsStringSync())['entries'] as List)
        .map((e) => CompendiumEntry.fromJson(Map<String, Object?>.from(e as Map)))
        .toList();
    expect(entries.length, 19);
    for (final e in entries) {
      expect(File(itemIconAsset(e.id)).existsSync(), isFalse, reason: '${e.id}: niente copie del file');
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: EntryIcon(entry: e)));
      final icon = tester.widget<ItemIcon>(find.byType(ItemIcon));
      expect(icon.itemId, languageIconId, reason: e.id);
    }
  });
}
