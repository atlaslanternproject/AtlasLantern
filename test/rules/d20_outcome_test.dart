// Test del Motore di base: vantaggio/svantaggio, prova d20, successo/fallimento,
// passaggi spiegati (lib/rules/advantage.dart, d20_test.dart, outcome.dart, explain.dart).
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:atlaslantern_flutter/rules/d20_test.dart';
import 'package:atlaslantern_flutter/rules/explain.dart';
import 'package:atlaslantern_flutter/rules/outcome.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('vantaggio e svantaggio', () {
    test('le fonti non si sommano e si annullano', () {
      expect(resolveRollMode(advantageSources: 0, disadvantageSources: 0), RollMode.normal);
      expect(resolveRollMode(advantageSources: 3, disadvantageSources: 0), RollMode.advantage);
      expect(resolveRollMode(advantageSources: 0, disadvantageSources: 2), RollMode.disadvantage);
      expect(resolveRollMode(advantageSources: 3, disadvantageSources: 1), RollMode.normal);
    });

    test('dado tenuto', () {
      expect(keptD20(RollMode.advantage, [4, 17]), 17);
      expect(keptD20(RollMode.disadvantage, [4, 17]), 4);
      expect(keptD20(RollMode.normal, [9]), 9);
      expect(d20Count(RollMode.normal), 1);
      expect(d20Count(RollMode.advantage), 2);
    });

    test('Ispirazione eroica: si usa il nuovo dado anche se peggiore', () {
      expect(heroicReroll([4, 17], 1, 2), [4, 2]);
      expect(keptD20(RollMode.advantage, heroicReroll([4, 17], 1, 2)), 4);
    });
  });

  group('prova d20', () {
    test('totale spiegato "14 + 5 = 19"', () {
      final r = resolveD20Test(
          const D20TestInput(kind: D20TestKind.check, abilityMod: 3, proficiency: 2), [14]);
      expect(r.total.value, 19);
      expect(formula(r.total), '14 + 3 + 2 = 19');
    });

    test('Indebolimento: −2 per livello', () {
      final r = resolveD20Test(
          const D20TestInput(kind: D20TestKind.save, abilityMod: 1, exhaustionLevel: 2), [10]);
      expect(r.total.value, 7);
      expect(formula(r.total), '10 + 1 − 4 = 7');
    });

    test('con vantaggio tiene il più alto e mostra entrambi', () {
      final r = resolveD20Test(
          const D20TestInput(kind: D20TestKind.check, mode: RollMode.advantage), [3, 15]);
      expect(r.kept, 15);
      expect(r.dice, [3, 15]);
    });

    test('dado fuori da 1–20 rifiutato', () {
      expect(() => resolveD20Test(const D20TestInput(kind: D20TestKind.check), [21]),
          throwsRangeError);
    });
  });

  group('successo e fallimento', () {
    OutcomeResult o(D20TestKind k, int nat, int tot, int dc) =>
        resolveOutcome(kind: k, natural: nat, total: tot, target: dc);

    test('uguale alla CD = successo', () {
      expect(o(D20TestKind.check, 10, 15, 15).outcome, Outcome.success);
      expect(o(D20TestKind.check, 10, 14, 15).outcome, Outcome.failure);
    });

    test('20 e 1 naturali contano solo negli attacchi', () {
      expect(o(D20TestKind.attack, 20, 21, 30).outcome, Outcome.criticalHit);
      expect(o(D20TestKind.attack, 1, 30, 10).outcome, Outcome.automaticMiss);
      expect(o(D20TestKind.check, 20, 22, 25).outcome, Outcome.failure);
      expect(o(D20TestKind.save, 1, 16, 15).outcome, Outcome.success);
    });

    test('CD nascosta e ultima parola al DM', () {
      final r = resolveOutcome(
          kind: D20TestKind.check, natural: 5, total: 8, target: 15, targetHidden: true);
      expect(r.targetHidden, isTrue);
      expect(r.isSuccess, isFalse);
      final dm = r.withDmOverride(true);
      expect(dm.isSuccess, isTrue);
      expect(dm.dmOverride, isTrue);
      expect(dm.targetHidden, isTrue);
    });
  });

  test('segni tipografici', () {
    expect(signed(5), '+5');
    expect(signed(-3), '−3');
    expect(signed(0), '0');
  });
}
