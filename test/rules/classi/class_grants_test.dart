// CLASSI — cosa danno privilegi e opzioni, consigliati e chiavi delle scelte (30/12/2026), sui dati veri.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  test('lingue, incantesimi sempre preparati e difesa senza armatura', () {
    expect(klass('CLS004').grants.single.languages, ['LNG013']);
    expect(klass('CLS004').grants.single.spells, ['SPL039']);
    expect(klass('CLS006').grants.single.languages, ['LNG015']);
    final barbarian = klass('CLS001').grants.single.unarmoredDefense!, monk = klass('CLS008').grants.single.unarmoredDefense!;
    expect([barbarian.ability, barbarian.shield, monk.ability, monk.shield], ['AST003', true, 'AST005', false]);
  });

  test('opzioni: Taumaturgo un trucchetto, Protettore armi e armature, Patto del tomo 3 + 2 rituali', () {
    final cleric = klass('CLS003').choices.first.options;
    expect(cleric.first.grants.armor, ['heavy']);
    expect((cleric.last.grants.picks.single.count, cleric.last.grants.picks.single.list), (1, 'cleric'));
    final tome = klass('CLS012').choices.first.options.firstWhere((o) => o.code == 'pactOfTheTome').grants.picks;
    expect([for (final p in tome) (p.count, p.level, p.ritual, p.list)], [(3, 0, false, null), (2, 1, true, null)]);
  });

  test('consigliati quanti ne chiede il 1° livello', () {
    for (final e in classEntries()) {
      final c = ClassData.fromData(e.data)!;
      if (c.recommended.isEmpty) continue;
      expect((c.recommended['cantrips'] ?? const []).length, cantripsKnown(c, 1), reason: e.id);
      expect((c.recommended['book'] ?? c.recommended['prepared'])!.length,
          spellbookSpells(c, 1) > 0 ? spellbookSpells(c, 1) : preparedSpells(c, 1), reason: e.id);
    }
  });

  test('chiavi: al massimo 40 caratteri, senza punti, mai due uguali', () {
    expect(choiceKey('mysticArcanum', 11, pick: 'spell', spellLevel: 6), 'mysticArcanum_11_spell_6');
    expect(choiceKey('expertise', 2, pick: 'expertise'), 'expertise_2');
    for (final e in classEntries()) {
      final keys = [for (final c in ClassData.fromData(e.data)!.choices) classChoiceKey(c)];
      expect(keys.toSet().length, keys.length, reason: e.id);
      expect(keys.every((k) => k.length <= 40 && !k.contains('.')), isTrue);
    }
  });

  test('dati sbagliati si vedono', () {
    final d = Map<String, Object?>.from(classEntries().first.data);
    expect(classProblems({...d, 'standardArray': {'AST001': 15}}), isNotEmpty);
    expect(classProblems({...d, 'recommended': {'cantrips': ['X']}}), isNotEmpty);
    expect(classProblems({...d, 'grants': [{'feature': 'nonEsiste', 'level': 1}]}), isNotEmpty);
  });
}
