// Test del collegamento compendio → motore: effetti delle condizioni dal pacchetto
// e modalità finale della prova (condizioni + scelta del giocatore).
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/condition_effects.dart';
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:atlaslantern_flutter/rules/conditions.dart';
import 'package:atlaslantern_flutter/rules/d20_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final pack = CompendiumPack.fromJson(
      jsonDecode(File('assets/compendium/conditions_srd.json').readAsStringSync()) as Map<String, Object?>);
  final effects = conditionEffectsFrom(pack.entries);

  test('effetti presi dal pacchetto per tutte le 15 condizioni', () {
    expect(effects.length, 15);
    expect(effects[Condition.poisoned], containsAll(['disadvantage.attack', 'disadvantage.check']));
  });

  test('Avvelenato: prova con svantaggio; con Vantaggio scelto si annullano', () {
    expect(modeWithConditions(RollMode.normal, {Condition.poisoned}, effects), RollMode.disadvantage);
    expect(modeWithConditions(RollMode.advantage, {Condition.poisoned}, effects), RollMode.normal);
    expect(modeWithConditions(RollMode.normal, const {}, effects), RollMode.normal);
  });

  test('Invisibile + Avvelenato in attacco: si annullano', () {
    expect(
        modeWithConditions(RollMode.normal, {Condition.invisible, Condition.poisoned}, effects,
            kind: D20TestKind.attack),
        RollMode.normal);
  });
}
