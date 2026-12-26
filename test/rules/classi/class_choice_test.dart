// Scelte dei privilegi (26/12/2026): ogni scelta dice quando si cambia (testo SRD 5.2.1 di ogni
// privilegio), gli effetti a ogni uso non si salvano e hanno il loro limite, e le scelte che
// prima erano solo testo (Maestria, Padronanza delle armi, lingue…) sono dati.
// Se fallisce: lib/rules/classi/class_choice.dart, class_check.dart o i dati delle classi.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';
import 'classi_helpers.dart';

ClassChoice _choice(ClassData c, String feature, {int? level, String? pick}) =>
    c.choices.firstWhere((ch) => ch.feature == feature && (level == null || ch.level == level) && (pick == null || ch.pick == pick));

SubclassData _sub(String id) => SubclassData.fromData(packEntries('classes_srd.json', subclassType).singleWhere((e) => e.id == id).data)!;

void main() {
  test('Colpo brutale e Colpo astuto: a ogni uso, non si salvano; 2 effetti insieme al 17° e all\'11°', () {
    final barb = klass('CLS001'), rogue = klass('CLS006');
    final brutal = _choice(barb, 'brutalStrike'), improved = _choice(barb, 'improvedBrutalStrike');
    final cunning = _choice(rogue, 'cunningStrike'), devious = _choice(rogue, 'deviousStrikes');
    for (final ch in [brutal, improved, cunning, devious]) {
      expect(ch.change, ChoiceChange.perUse, reason: ch.feature);
      expect(ch.stored, isFalse, reason: ch.feature);
    }
    expect([9, 13, 16, 17, 20].map((l) => choiceCountAt(barb, brutal, l)), [1, 1, 1, 2, 2]);
    expect([13, 16, 17].map((l) => choiceCountAt(barb, improved, l)), [1, 1, 2]);
    expect([5, 10, 11, 14].map((l) => choiceCountAt(rogue, cunning, l)), [1, 1, 2, 2]);
    expect(choiceCountAt(rogue, devious, 13), 0);
    expect(choiceCountAt(rogue, devious, 14), 2);
    expect((improved.pool, devious.pool), ('brutalStrike', 'cunningStrike'));
  });

  test('quando si cambia: Stile del Guerriero al livello, Preda e Tattiche al riposo breve, terra al riposo lungo', () {
    expect(_choice(klass('CLS005'), 'fightingStyle').change, ChoiceChange.levelUp);
    expect(_choice(klass('CLS009'), 'fightingStyle').change, ChoiceChange.never);
    expect(_choice(klass('CLS011'), 'metamagic').change, ChoiceChange.levelUp);
    expect(_choice(klass('CLS012'), 'eldritchInvocations').change, ChoiceChange.levelUp);
    final hunter = _sub('SCL010');
    expect(hunter.choices.map((c) => c.change), [ChoiceChange.shortRest, ChoiceChange.shortRest]);
    final land = _sub('SCL004').choices.single;
    expect((land.change, land.options.map((o) => o.code).join(',')), (ChoiceChange.longRest, 'arid,polar,temperate,tropical'));
    final champion = _sub('SCL005').choices.single;
    expect((champion.level, champion.featCategory, champion.change), (7, 'fightingStyle', ChoiceChange.never));
  });

  test('scelte che erano solo testo: Maestria, padronanze, lingue, abilità, incantesimi, forme, danni', () {
    final bard = _choice(klass('CLS002'), 'expertise');
    expect((bard.pick, bard.change), ('expertise', ChoiceChange.never));
    expect(bard.countByLevel, {2: 2, 9: 4});
    expect(_choice(klass('CLS006'), 'expertise').countByLevel, {1: 2, 6: 4});
    expect(_choice(klass('CLS007'), 'scholar').from, ['ABL003', 'ABL018', 'ABL006', 'ABL011', 'ABL012', 'ABL016']);
    final fighter = klass('CLS005');
    final mastery = _choice(fighter, 'weaponMastery');
    expect((mastery.countColumn, mastery.change, choiceCountAt(fighter, mastery, 16)), ('weaponMastery', ChoiceChange.longRest, 6));
    expect(_choice(fighter, 'tacticalMaster').from, ['WPM004', 'WPM005', 'WPM006']);
    expect(_choice(klass('CLS010'), 'deftExplorer', pick: 'language').count, 2);
    expect(_choice(klass('CLS006'), 'thievesCant').pick, 'language');
    expect(_choice(klass('CLS001'), 'primalKnowledge').from, hasLength(6));
    final druid = klass('CLS004'), forms = _choice(druid, 'wildShape');
    expect([2, 4, 8, 20].map((l) => choiceCountAt(druid, forms, l)), [4, 6, 8, 8]);
    final warlock = klass('CLS012');
    expect(warlock.choices.where((c) => c.feature == 'mysticArcanum').map((c) => (c.level, c.spellLevel)), [(11, 6), (13, 7), (15, 8), (17, 9)]);
    expect(_sub('SCL002').choices.map((c) => '${c.pick} ${c.count} ${c.change.name}'), ['skill 3 never', 'spell 2 levelUp']);
    expect(_sub('SCL011').choices.single.from, ['DMG001', 'DMG003', 'DMG004', 'DMG006', 'DMG009']);
    final fiend = _sub('SCL012').choices.single;
    expect((fiend.from.length, fiend.from.contains('DMG005'), fiend.change), (12, false, ChoiceChange.shortRest));
  });

  test('controllo: change obbligatorio, pool solo verso una scelta a ogni uso, pick e from validi', () {
    const levels = {'a': 1, 'b': 1};
    List<String> problems(List<Map<String, Object?>> choices) => classChoiceProblems(choices, levels);
    Map<String, Object?> ch(String f, Map<String, Object?> extra) => {'feature': f, 'level': 1, 'options': [], 'pick': 'skill', ...extra};
    expect(problems([ch('a', {'count': 1, 'change': 'never'})]), isEmpty);
    expect(problems([ch('a', {'count': 1})]).single, contains('change'));
    expect(problems([ch('a', {'count': 1, 'change': 'sometimes'})]).single, contains('change'));
    expect(problems([ch('a', {'count': 1, 'change': 'perUse'}), ch('b', {'change': 'perUse', 'pool': 'a'})]), isEmpty);
    expect(problems([ch('a', {'count': 1, 'change': 'never'}), ch('b', {'change': 'perUse', 'pool': 'a'})]).single, contains('pool'));
    expect(problems([ch('a', {'count': 1, 'change': 'never', 'pick': 'dragon'})]).single, contains('pick'));
    expect(problems([ch('a', {'count': 1, 'change': 'never', 'from': ['XYZ001']})]).single, contains('from'));
    expect(problems([ch('a', {'count': 1, 'change': 'never', 'spellLevel': 3})]).single, contains('spellLevel'));
  });
}
