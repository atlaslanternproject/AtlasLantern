// Tre incantesimi allineati all'SRD 5.2.1 (30/12/2026, DA-CONFERMARE 61 punto 5): concentrazione e
// durata di Glifo di interdizione, Scrigno segreto e Gabbia di forza; il filtro Concentrazione
// mostra la Gabbia e non il Glifo. Se fallisce: tool/compendium/source/spells.json.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_filters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final spells = CompendiumPack.fromJson(jsonDecode(File('assets/compendium/spells_srd.json').readAsStringSync()) as Map<String, Object?>).entries;
  CompendiumEntry s(String id) => spells.firstWhere((e) => e.id == id);

  test('concentrazione e durata come nell\'SRD, voci ancora approvate', () {
    for (final (id, concentration, duration, it) in [
      ('SPL149', false, 'Until dispelled or triggered', 'finché non viene dissolto o innescato'),
      ('SPL213', false, 'Until dispelled', 'finché non viene dissolto'),
      ('SPL307', true, 'up to 1 hour', 'fino a 1 ora'),
    ]) {
      final d = s(id).data;
      expect(d['concentration'], concentration, reason: id);
      expect(d['duration'], duration, reason: id);
      expect((d['headerIt']! as Map)['duration'], it, reason: id);
      expect(s(id).isApproved, isTrue, reason: id);
    }
  });

  test('filtro Concentrazione: Gabbia di forza sì, Glifo di interdizione no', () {
    final shown = {for (final e in spells) if (const EntryFilters(concentration: true).matches(e)) e.id};
    expect(shown, contains('SPL307'));
    expect(shown, isNot(contains('SPL149')));
  });
}
