// FILTRI DEGLI INCANTESIMI per tipo di danno e tiro salvezza (29/12/2026, Parte 8): i valori
// vengono dai dati di tiro (SAZ) veri del pacchetto SRD; anche i tipi "a scelta" contano.
// Più il CONFRONTO: righe unite per etichetta, "—" e differenze.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/entry_filters.dart';
import 'package:atlaslantern_flutter/compendium/presentation/compare/compare_rows.dart';
import 'package:atlaslantern_flutter/rules/incantesimi/spell_action.dart';
import 'package:flutter_test/flutter_test.dart';
import 'browse_test.dart' show fireball, shield;

void main() {
  final actions = {
    for (final a in ((jsonDecode(File('assets/compendium/spell_actions_srd.json').readAsStringSync()) as Map)['entries']
            as List)
        .cast<Map>())
      (a['data'] as Map)['spell'] as String: SpellAction.fromData((a['data'] as Map).cast())!,
  };

  test('fuoco: Palla di fuoco (danno fisso) e Sfera cromatica (tipo a scelta)', () {
    final f = SpellRollFilters.of(actions, damage: 'DMG004');
    expect(f.ids, containsAll(['SPL162', 'SPL025']));
    expect(f.active, 1);
    expect(damagesOf(actions['SPL025']!), contains('DMG001'));
  });

  test('tiro salvezza su Destrezza + fuoco: c\'è Palla di fuoco, non Sfera cromatica (per colpire)', () {
    final f = SpellRollFilters.of(actions, damage: 'DMG004', save: 'AST002');
    expect(f.ids, contains('SPL162'));
    expect(f.ids, isNot(contains('SPL025')));
    expect(f.active, 2);
  });

  test('nessun valore = nessun filtro; nei filtri degli incantesimi conta come gli altri', () {
    expect(SpellRollFilters.of(actions).ids, isNull);
    final f = EntryFilters(spellRoll: SpellRollFilters.of(actions, damage: 'DMG004'));
    expect(f.active, 1);
    expect(f.matches(fireball), isTrue);
    expect(f.matches(shield), isFalse);
    expect(const EntryFilters().matches(shield), isTrue);
  });

  test('confronto: righe unite per etichetta, valore mancante e differenze', () {
    final rows = compareRows([('Livello', '3'), ('Scuola', 'Evocazione')], [('Livello', '1'), ('Scuola', 'Evocazione'), ('Rituale', 'Sì')]);
    expect([for (final r in rows) r.label], ['Livello', 'Scuola', 'Rituale']);
    expect(rows[0].differs, isTrue);
    expect(rows[1].differs, isFalse);
    expect(rows[2].left, isNull);
    expect(rows[2].differs, isTrue);
  });
}
