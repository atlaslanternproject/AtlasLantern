// Dati di tiro degli incantesimi (24/12/2026): lo schema (spell_action.dart) accetta i dati
// veri del pacchetto spell_actions e rifiuta quelli sbagliati, dicendo perché.
// Se fallisce: lib/rules/incantesimi/spell_action.dart o tool/compendium/source/spell_actions/.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  final actions = packEntries('spell_actions_srd.json', spellActionType);

  test('tutti i dati veri sono validi e collegati a un incantesimo SRD', () {
    final spells = packIds('spells_srd.json');
    expect(actions, isNotEmpty);
    for (final e in actions) {
      expect(spellActionProblems(e.data), isEmpty, reason: e.id);
      expect(SpellAction.fromData(e.data), isNotNull, reason: e.id);
      expect(spells, contains(e.data['spell']), reason: e.id);
      expect(e.links, [e.data['spell']], reason: e.id);
    }
    expect(actions.map((e) => e.data['spell']).toSet().length, actions.length, reason: 'un solo dato per incantesimo');
  });

  test('il campione (lotto 1) copre tutti i casi dello schema', () {
    final sample = [for (final e in actions) if (e.data['batch'] == 1) SpellAction.fromData(e.data)!];
    expect(sample.length, 10);
    expect(sample.any((a) => a.attack != null), isTrue);
    expect(sample.any((a) => a.onSave == 'half'), isTrue);
    expect(sample.any((a) => a.needsMod), isTrue);
    expect(sample.any((a) => a.count > 1), isTrue);
    expect(sample.any((a) => a.rolls.where((r) => r.kind == SpellRollKind.damage).length > 1), isTrue);
    expect(sample.any((a) => a.rolls.any((r) => r.perTurn)), isTrue);
    expect(sample.any((a) => a.cantrip == 'dice'), isTrue);
    expect(sample.any((a) => a.cantrip == 'count'), isTrue);
    expect(sample.any((a) => a.has(SpellRollKind.heal)), isTrue);
    expect(sample.any((a) => a.has(SpellRollKind.tempHp)), isTrue);
  });

  test('dati sbagliati: ogni problema detto', () {
    Map<String, Object?> ok() => {
          'spell': 'SPL162',
          'batch': 1,
          'rolls': [
            {'dice': '8d6', 'kind': 'damage', 'damage': 'DMG004'},
          ],
        };
    expect(spellActionProblems(ok()), isEmpty);
    expect(spellActionProblems({...ok(), 'spell': 'OBJ001'}), contains('spell non valido'));
    expect(spellActionProblems({...ok(), 'rolls': []}), contains('rolls mancante'));
    expect(spellActionProblems({...ok(), 'rolls': [{'dice': '8d7', 'kind': 'damage', 'damage': 'DMG004'}]}), contains('dadi "8d7" non validi'));
    expect(spellActionProblems({...ok(), 'rolls': [{'dice': '8d6', 'kind': 'damage'}]}), contains('tipo di danno mancante'));
    expect(spellActionProblems({...ok(), 'rolls': [{'dice': '2d8', 'kind': 'heal', 'damage': 'DMG004'}]}), contains('tipo di danno solo per i danni'));
    expect(spellActionProblems({...ok(), 'save': 'AST002'}), contains('onSave e save vanno insieme'));
    expect(spellActionProblems({...ok(), 'save': 'AST009', 'onSave': 'half'}), contains('save sconosciuto'));
    expect(spellActionProblems({...ok(), 'upcast': {'from': 3}}), contains('upcast senza aumento'));
    expect(spellActionProblems({...ok(), 'upcast': {'from': 3, 'add': [{'roll': 4, 'dice': '1d6'}]}}), contains('upcast.add non valido'));
    expect(spellActionProblems({...ok(), 'cantrip': 'dice', 'upcast': {'from': 1, 'count': 1}}), contains('un trucchetto non usa slot superiori'));
    expect(spellActionProblems({...ok(), 'trigger': 'sempre'}), contains('trigger sconosciuto'));
    expect(spellActionProblems({...ok(), 'rolls': [{'dice': '2d8', 'kind': 'heal', 'onHit': true}]}), contains('onHit solo per i danni'));
    expect(spellActionProblems({...ok(), 'attack': 'melee', 'rolls': [{'dice': '1d6', 'kind': 'damage', 'damage': 'DMG004', 'onHit': true}]}),
        contains(startsWith('onHit non serve')));
  });
}
