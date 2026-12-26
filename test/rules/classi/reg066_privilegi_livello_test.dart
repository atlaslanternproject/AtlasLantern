// REG066: privilegi e colonne della classe a un livello (24/12/2026), dati veri SRD 5.2.1.
// Se fallisce: lib/rules/classi/reg066_privilegi_livello.dart o i dati delle classi.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  test('Barbaro: Ire, Danni dell\'ira e Padronanza d\'armi in tutti i 20 livelli', () {
    final c = klass('CLS001');
    const rages = [2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6, 6, 6, 6];
    const mastery = [2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4];
    for (var l = 1; l <= 20; l++) {
      expect(classColumnAt(c, 'rages', l), rages[l - 1], reason: 'livello $l');
      expect(classColumnAt(c, 'rageDamage', l), l < 9 ? '+2' : l < 16 ? '+3' : '+4', reason: 'livello $l');
      expect(classColumnAt(c, 'weaponMastery', l), mastery[l - 1], reason: 'livello $l');
    }
    expect(classFeaturesAt(c, 1).map((f) => f.name['en']), ['Rage', 'Unarmored Defense', 'Weapon Mastery']);
    expect(classFeaturesAt(c, 1).first.name['it'], 'Ira');
    expect(classFeaturesAt(c, 20).single.name['en'], 'Primal Champion');
  });

  test('Bardo, Chierico, Druido: Dado bardico, Incanalare divinità, Forma selvatica', () {
    expect([for (var l = 1; l <= 20; l++) classColumnAt(klass('CLS002'), 'bardicDie', l)],
        [...List.filled(4, 'D6'), ...List.filled(5, 'D8'), ...List.filled(5, 'D10'), ...List.filled(6, 'D12')]);
    expect([for (var l = 1; l <= 20; l++) classColumnAt(klass('CLS003'), 'channelDivinity', l)],
        [null, ...List.filled(4, 2), ...List.filled(12, 3), ...List.filled(3, 4)]);
    expect([for (var l = 1; l <= 20; l++) classColumnAt(klass('CLS004'), 'wildShape', l)],
        [null, ...List.filled(4, 2), ...List.filled(11, 3), ...List.filled(4, 4)]);
  });

  test('Guerriero, Ladro, Monaco: colonne della tabella in tutti i 20 livelli', () {
    List<Object?> col(String id, String code) => [for (var l = 1; l <= 20; l++) classColumnAt(klass(id), code, l)];
    expect(col('CLS005', 'secondWind'), [...List.filled(3, 2), ...List.filled(6, 3), ...List.filled(11, 4)]);
    expect(col('CLS005', 'weaponMastery'), [...List.filled(3, 3), ...List.filled(6, 4), ...List.filled(6, 5), ...List.filled(5, 6)]);
    expect(col('CLS006', 'sneakAttack'), [for (var l = 1; l <= 20; l++) '${(l + 1) ~/ 2}d6']);
    expect(col('CLS008', 'martialArts'), [...List.filled(4, '1d6'), ...List.filled(6, '1d8'), ...List.filled(6, '1d10'), ...List.filled(4, '1d12')]);
    expect(col('CLS008', 'focusPoints'), [null, for (var l = 2; l <= 20; l++) l]);
    expect(col('CLS008', 'unarmoredMovement'), [null, ...List.filled(4, 10), ...List.filled(4, 15), ...List.filled(4, 20), ...List.filled(4, 25), ...List.filled(3, 30)]);
  });

  test('Guerriero: Attacco extra al 5°, due al 11°, tre al 20°; Ladro: Colpo di fortuna al 20°', () {
    final f = klass('CLS005');
    expect(classFeaturesAt(f, 5).map((x) => x.code), contains('extraAttack'));
    expect(classFeaturesAt(f, 11).map((x) => x.code), contains('twoExtraAttacks'));
    expect(classFeaturesAt(f, 20).single.code, 'threeExtraAttacks');
    expect(classFeaturesAt(klass('CLS006'), 20).single.name['en'], 'Stroke of Luck');
  });

  test('Paladino, Ranger, Stregone, Warlock: colonne della tabella in tutti i 20 livelli', () {
    List<Object?> col(String id, String code) => [for (var l = 1; l <= 20; l++) classColumnAt(klass(id), code, l)];
    expect(col('CLS009', 'channelDivinity'), [null, null, ...List.filled(8, 2), ...List.filled(10, 3)]);
    expect(col('CLS010', 'favoredEnemy'), [...List.filled(4, 2), ...List.filled(4, 3), ...List.filled(4, 4), ...List.filled(4, 5), ...List.filled(4, 6)]);
    expect(col('CLS011', 'sorceryPoints'), [null, for (var l = 2; l <= 20; l++) l]);
    expect(col('CLS012', 'invocations'), [1, 3, 3, 3, 5, 5, 6, 6, 7, 7, 7, 8, 8, 8, 9, 9, 9, 10, 10, 10]);
  });

  test('scelte contate per livello: suppliche dalla colonna, metamagia 2/4/6, stile di combattimento', () {
    final warlock = klass('CLS012'), sorcerer = klass('CLS011'), paladin = klass('CLS009');
    final inv = warlock.choices.firstWhere((c) => c.feature == 'eldritchInvocations');
    expect(inv.options, hasLength(28));
    expect([for (var l = 1; l <= 20; l++) choiceCountAt(warlock, inv, l)], [1, 3, 3, 3, 5, 5, 6, 6, 7, 7, 7, 8, 8, 8, 9, 9, 9, 10, 10, 10]);
    expect(inv.options.firstWhere((o) => o.code == 'devouringBlade').prerequisite, {'level': 12, 'invocation': 'thirstingBlade'});
    expect(inv.options.where((o) => o.repeatable).map((o) => o.code), ['agonizingBlast', 'eldritchSpear', 'lessonsOfTheFirstOnes', 'repellingBlast']);
    final meta = sorcerer.choices.single;
    expect(meta.options, hasLength(10));
    expect([1, 2, 9, 10, 16, 17, 20].map((l) => choiceCountAt(sorcerer, meta, l)), [0, 2, 2, 4, 4, 6, 6]);
    final style = paladin.choices.firstWhere((c) => c.feature == 'fightingStyle');
    expect((style.level, style.featCategory, style.options.single.code), (2, 'fightingStyle', 'blessedWarrior'));
    expect(choiceCountAt(paladin, style, 1), 0);
    expect(choiceCountAt(paladin, style, 2), 1);
  });

  test('privilegi fino a un livello: in ordine, senza quelli dei livelli dopo', () {
    final upTo5 = classFeaturesUpTo(klass('CLS002'), 5);
    expect(upTo5.every((f) => f.level <= 5), isTrue);
    expect(upTo5.last.code, 'fontOfInspiration');
    expect(() => classFeaturesAt(klass('CLS002'), 21), throwsRangeError);
  });
}
