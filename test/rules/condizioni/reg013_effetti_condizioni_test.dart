// REG013 — Effetti delle condizioni attive: lib/rules/condizioni/reg013_effetti_condizioni.dart.
// Esempio della regola: Privo di sensi → effetti di Privo di sensi + Incapacitato + Prono.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG013: Effetti delle condizioni attive', () {
    final fx = activeEffects({Condition.unconscious}, {
      Condition.unconscious: ['includes.incapacitated', 'includes.prone', 'fail.save.str'],
      Condition.incapacitated: ['no.actions'],
      Condition.prone: ['crawl.only'],
    });
    expect(fx, containsAll(['no.actions', 'crawl.only', 'fail.save.str']));
    expect(knownEffects, contains('speed.zero'));
  });
}
