// "Metà dei danni" (30/12/2026): nei pacchetti pubblici nessun dato di tiro ha onSave
// diverso da quello che dice il testo italiano, tranne le eccezioni con il motivo.
// Voci finte per il controllo in sé. Se fallisce: lib/compendium/domain/half_save_check.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/half_save_check.dart';
import 'package:flutter_test/flutter_test.dart';

List<CompendiumEntry> _pack(String f) =>
    CompendiumPack.fromJson(jsonDecode(File('assets/compendium/$f').readAsStringSync()) as Map<String, Object?>).entries;

CompendiumEntry _fake(String id, String type, Map<String, Object?> data, [String it = '']) => CompendiumEntry.fromJson({
      'id': id,
      'slug': 'x.$id',
      'type': type,
      'source': 'srd52',
      'name': {'it': id, 'en': id},
      'text': {'it': it},
      'data': data,
    });

void main() {
  test('pacchetti pubblici: nessun avviso tranne le eccezioni', () {
    final ex = (jsonDecode(File('tool/compendium/half_save_exceptions.json').readAsStringSync()) as Map).cast<String, String>();
    final spells = {for (final e in _pack('spells_srd.json')) e.id: e};
    expect(halfSaveWarnings(_pack('spell_actions_srd.json'), spells, ex), isEmpty);
    expect(halfSaveWarnings(_pack('spell_actions_srd.json'), spells, const {}), hasLength(ex.length));
  });

  test('voci finte: avviso nei due versi', () {
    final spell = _fake('SPL001', 'spell', {}, 'Se lo supera subisce la metà dei danni.');
    final plain = _fake('SPL002', 'spell', {}, 'Se lo supera non succede niente.');
    Map<String, Object?> d(String spl, String onSave) => {
          'spell': spl, 'batch': 1, 'save': 'AST002', 'onSave': onSave,
          'rolls': [{'dice': '1d6', 'kind': 'damage', 'damage': 'DMG001'}],
        };
    final spells = {'SPL001': spell, 'SPL002': plain};
    final bad = [_fake('SAZ901', 'spell_action', d('SPL001', 'none')), _fake('SAZ902', 'spell_action', d('SPL002', 'half'))];
    final ok = [_fake('SAZ903', 'spell_action', d('SPL001', 'half')), _fake('SAZ904', 'spell_action', d('SPL002', 'none'))];
    expect(halfSaveWarnings(bad, spells, const {}), hasLength(2));
    expect(halfSaveWarnings(ok, spells, const {}), isEmpty);
    expect(halfSaveWarnings(bad, spells, const {'SAZ901': 'motivo', 'SAZ902': 'motivo'}), isEmpty);
  });
}
