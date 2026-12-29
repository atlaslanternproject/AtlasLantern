// INCANTESIMI CHE SI TIRANO (29/12/2026, Parte 6): ogni incantesimo SRD ha i suoi dati di tiro
// (SAZ) oppure il motivo per cui non li ha. Se un incantesimo nuovo non ha né l'uno né l'altro,
// o ha tutti e due, il test lo dice. Le voci SAZ valide anche con le aggiunte allo schema.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/spell_roll_reasons.dart';
import 'package:atlaslantern_flutter/rules/incantesimi/spell_action.dart';
import 'package:flutter_test/flutter_test.dart';

List<Map> _entries(String pack) =>
    ((jsonDecode(File('assets/compendium/${pack}_srd.json').readAsStringSync()) as Map)['entries'] as List).cast<Map>();

void main() {
  final spells = _entries('spells');
  final actions = _entries('spell_actions');
  final reasons = parseSpellRollReasons(File(spellRollReasonsAsset).readAsStringSync());

  test('339 su 339: dati di tiro o motivo, mai tutti e due', () {
    final withSaz = {for (final a in actions) (a['data'] as Map)['spell']};
    expect(spells.length, 339);
    final missing = [for (final s in spells) if (!withSaz.contains(s['id']) && !reasons.containsKey(s['id'])) s['id']];
    final both = [for (final s in spells) if (withSaz.contains(s['id']) && reasons.containsKey(s['id'])) s['id']];
    expect(missing, isEmpty);
    expect(both, isEmpty);
    expect(withSaz.length + reasons.length, 339);
  });

  test('tutte le voci SAZ si leggono (anche solo tiro salvezza, bonus, tipo a scelta)', () {
    final bad = [for (final a in actions) if (SpellAction.fromData((a['data'] as Map).cast()) == null) a['id']];
    expect(bad, isEmpty);
    final hold = actions.firstWhere((a) => (a['data'] as Map)['spell'] == 'SPL074');
    final h = SpellAction.fromData((hold['data'] as Map).cast())!;
    expect(h.rolls, isEmpty);
    expect(h.save?.code, 'AST005');
    final bless = SpellAction.fromData((actions.firstWhere((a) => (a['data'] as Map)['spell'] == 'SPL007')['data'] as Map).cast())!;
    expect(bless.rolls.single.kind, SpellRollKind.bonus);
    final orb = SpellAction.fromData((actions.firstWhere((a) => (a['data'] as Map)['spell'] == 'SPL025')['data'] as Map).cast())!;
    expect(orb.rolls.single.damage, isNull);
    expect(orb.rolls.single.damageOptions, hasLength(6));
  });

  test('schema: senza dadi solo con tiro per colpire o tiro salvezza; tipo a scelta valido', () {
    expect(spellActionProblems({'spell': 'SPL900', 'batch': 1, 'rolls': []}), contains('rolls mancante'));
    expect(spellActionProblems({'spell': 'SPL900', 'batch': 1, 'save': 'AST005', 'onSave': 'none', 'rolls': []}), isEmpty);
    expect(
      spellActionProblems({'spell': 'SPL900', 'batch': 1, 'rolls': [{'dice': '1d6', 'kind': 'damage', 'damageOptions': ['DMG004']}]}),
      contains('damageOptions non valido'),
    );
    expect(
      spellActionProblems({'spell': 'SPL900', 'batch': 1, 'rolls': [{'dice': '1d4', 'kind': 'bonus', 'damage': 'DMG004'}]}),
      contains('tipo di danno solo per i danni'),
    );
  });

  test('SPL237: correzione approvata "superiore al 5º"', () {
    final e = spells.firstWhere((s) => s['id'] == 'SPL237');
    expect(((e['higherLevels'] as Map)['it'] as String), contains('superiore al 5º'));
  });
}
