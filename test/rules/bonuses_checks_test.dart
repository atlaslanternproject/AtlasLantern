// Bonus della scheda e avvisi delle regole (08/12/2026): tiri salvezza, attacchi,
// Percezione passiva, crescita dei trucchetti (5/11/17), e controlli che NON cambiano
// mai la scheda (solo avvisi). Se fallisce: lib/rules/bonuses.dart, sheet_checks.dart.
import 'package:atlaslantern_flutter/rules/bonuses.dart';
import 'package:atlaslantern_flutter/rules/explain.dart';
import 'package:atlaslantern_flutter/rules/sheet_checks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tiro salvezza spiegato; senza competenza niente competenza', () {
    final s = savingThrowBonus(abilityMod: 4, proficient: true, proficiency: 3, bonus: 2);
    expect(formula(s), '4 + 3 + 2 = 9');
    expect(savingThrowBonus(abilityMod: -1, proficient: false, proficiency: 3).value, -1);
  });

  test('Percezione passiva = 10 + bonus della prova', () {
    expect(passivePerception(wisMod: 2, proficient: true, proficiency: 3).value, 15);
    expect(passivePerception(wisMod: 0, proficient: false, proficiency: 2).value, 10);
  });

  test('trucchetti: 1, 2, 3, 4 dadi ai livelli 1, 5, 11, 17', () {
    expect([1, 4, 5, 10, 11, 16, 17, 20].map(cantripScale), [1, 1, 2, 2, 3, 3, 4, 4]);
  });

  test('talenti di classe ai livelli 4, 8, 12, 16; sottoclasse al 3°', () {
    expect(checkClassFeats('f', classLevel: 3, recorded: 0), isNull);
    expect(checkClassFeats('f', classLevel: 8, recorded: 1)!.rules, 2);
    expect(checkSubclass('s', classLevel: 3, hasSubclass: true), isNull);
    expect(checkSubclass('s', classLevel: 2, hasSubclass: true)!.kind, NoticeKind.suggestion);
  });
}
