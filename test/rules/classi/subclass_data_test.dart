// Sottoclassi (24/12/2026): le 12 dell'SRD 5.2.1, una per classe, con i privilegi ai livelli
// "Privilegio della sottoclasse" della classe, incantesimi sempre preparati collegati agli
// incantesimi del compendio (nessuna copia) e le scelte come dati.
// Se fallisce: dati in tool/compendium/source/classes/scl0xx_*/ o lib/rules/classi/subclass_data.dart.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';
import 'classi_helpers.dart';

void main() {
  final subs = packEntries('classes_srd.json', subclassType)..sort((a, b) => a.id.compareTo(b.id));
  final spellIds = packEntries('spells_srd.json', 'spell').map((e) => e.id).toSet();
  SubclassData sub(String id) => SubclassData.fromData(subs.singleWhere((e) => e.id == id).data)!;

  test('12 sottoclassi, SCL001–012 nello stesso ordine delle classi, dati validi', () {
    expect(subs.map((e) => e.id), [for (var i = 1; i <= 12; i++) 'SCL${'$i'.padLeft(3, '0')}']);
    for (final e in subs) {
      expect(subclassProblems(e.data), isEmpty, reason: e.id);
      expect(SubclassData.fromData(e.data)!.classId, 'CLS${e.id.substring(3)}', reason: e.id);
      expect(e.links, contains(e.data['class']), reason: e.id);
      expect(e.name['it'], isNotEmpty, reason: e.id);
      expect(e.text['it'], isNotEmpty, reason: e.id);
      expect(e.text['en'], isNotEmpty, reason: e.id);
    }
  });

  test('privilegi ai livelli della sottoclasse nella tabella della classe (3° e "Privilegio della sottoclasse")', () {
    for (final e in subs) {
      final s = SubclassData.fromData(e.data)!;
      final c = klass(s.classId);
      final allowed = {3, for (final f in c.features) if (f.code == subclassFeatureCode) f.level};
      expect(s.features.map((f) => f.level).toSet(), allowed, reason: e.id);
      for (final f in s.features) {
        expect(f.name['it'], isNotEmpty, reason: '${e.id} ${f.code}');
        expect(f.name['en'], isNotEmpty, reason: '${e.id} ${f.code}');
      }
    }
  });

  test('incantesimi sempre preparati: esistono nel compendio e sono anche in links', () {
    for (final e in subs) {
      final s = SubclassData.fromData(e.data)!;
      final all = [...s.spells.values.expand((l) => l), for (final o in s.spellOptions) ...o.spells.values.expand((l) => l)];
      for (final id in all) {
        expect(spellIds, contains(id), reason: '${e.id} $id');
        expect(e.links, contains(id), reason: '${e.id} $id');
      }
    }
    expect(sub('SCL003').spells.map((k, v) => MapEntry(k, v.length)), {3: 4, 5: 2, 7: 2, 9: 2});
    expect(sub('SCL009').spells.keys, [3, 5, 9, 13, 17]);
    expect(sub('SCL012').spells[3], hasLength(4));
    expect(sub('SCL004').spellOptions.map((o) => o.code), ['arid', 'polar', 'temperate', 'tropical']);
    expect(sub('SCL004').spellOptions.every((o) => o.spells.keys.toList().join() == '3579' && o.spells[3]!.length == 3), isTrue);
  });

  test('Cacciatore: Preda del cacciatore e Tattiche difensive come scelte', () {
    final hunter = sub('SCL010');
    expect(hunter.choices.map((c) => '${c.feature} ${c.level}: ${c.options.map((o) => o.code).join(', ')}'), [
      'huntersPrey 3: colossusSlayer, hordeBreaker',
      'defensiveTactics 7: escapeTheHorde, multiattackDefense',
    ]);
  });
}
