// Test del collegamento Motore di base ↔ tiro di oggi: DiceService con
// vantaggio/svantaggio e CD, storico che salva e rilegge i campi nuovi, voci
// vecchie ancora leggibili, dettaglio "[14, 7] → 14 + 5 = 19".
import 'dart:math';
import 'package:atlaslantern_flutter/core/dice/dice_roll_format.dart';
import 'package:atlaslantern_flutter/core/dice/dice_service.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:atlaslantern_flutter/features/settings/domain/roll_history_entry.dart';
import 'package:atlaslantern_flutter/rules/advantage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vantaggio: due d20 e si tiene il più alto (1000 tiri)', () {
    final s = DiceService(random: Random(7));
    for (var i = 0; i < 1000; i++) {
      final r = s.roll(DiceType.d20, mode: RollMode.advantage, modifier: 2);
      expect(r.dice.length, 2);
      expect(r.naturalRoll, r.dice.reduce(max));
      expect(r.total, r.naturalRoll + 2);
    }
  });

  test('vantaggio ignorato per i dadi diversi dal d20, CD solo sul d20', () {
    final r = DiceService(random: Random(1)).roll(DiceType.d6, mode: RollMode.advantage, dc: 10);
    expect(r.dice.length, 1);
    expect(r.mode, RollMode.normal);
    expect(r.dc, isNull);
    expect(r.outcome, isNull);
  });

  test('esito contro la CD e CD nascosta', () {
    final ok = DiceService.fromDice(DiceType.d20, [12], modifier: 3, dc: 15);
    expect(ok.outcome!.isSuccess, isTrue);
    final ko = DiceService.fromDice(DiceType.d20, [3, 12],
        modifier: 3, mode: RollMode.disadvantage, dc: 15, dcHidden: true);
    expect(ko.naturalRoll, 3);
    expect(ko.outcome!.isSuccess, isFalse);
    expect(ko.outcome!.targetHidden, isTrue);
    expect(ko.detail, '[3, 12] → 3 + 3 = 6');
  });

  test('storico: salva e rilegge vantaggio e CD', () {
    final r = DiceService.fromDice(DiceType.d20, [14, 7],
        modifier: 5, mode: RollMode.advantage, dc: 15, dcHidden: true);
    final e = RollHistoryEntry(result: r, physical: true, at: DateTime(2026, 12, 8));
    final back = RollHistoryEntry.fromMap(e.toMap())!;
    expect(back.result.dice, [14, 7]);
    expect(back.result.mode, RollMode.advantage);
    expect(back.result.total, 19);
    expect(back.result.dc, 15);
    expect(back.result.dcHidden, isTrue);
    expect(back.physical, isTrue);
  });

  test('storico: le voci vecchie si leggono come prima', () {
    final old = {'dice': 'd20', 'natural': 9, 'modifier': 1, 'physical': false, 'at': 0};
    final e = RollHistoryEntry.fromMap(old)!;
    expect(e.result.total, 10);
    expect(e.result.mode, RollMode.normal);
    expect(e.result.dc, isNull);
    expect(e.result.detail, '9 + 1 = 10');
  });
}
