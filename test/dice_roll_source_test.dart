// "TIRA" SEGUE SEMPRE TORRE > GAMEPLAY (mockup 28/12/2026, regola 4 di Yato).
// UNICO punto che decide: rollsWithRealDice (dice_roll_action.dart). Questa prova legge tutto
// lib/ e FALLISCE se un pulsante nuovo tira i dadi per conto suo:
// - DiceService si crea solo in core/dice (servizio e provider);
// - ogni file che tira con diceServiceProvider deve passare dall'unico punto;
// - il pop-up del dado vero si apre solo da dice_roll_action.dart.
// Più le regole del Manuale per la carta di un incantesimo (spell_roll.dart).
// Se fallisce: far passare il pulsante nuovo da rollDice o da rollsWithRealDice.
import 'dart:io';

import 'package:atlaslantern_flutter/rules/incantesimi/spell_action.dart';
import 'package:atlaslantern_flutter/rules/incantesimi/spell_roll.dart';
import 'package:flutter_test/flutter_test.dart';

const _home = 'lib/features/settings/presentation/widgets/gameplay/dice_roll_action.dart';
const _core = {'lib/core/dice/dice_service.dart', 'lib/core/dice/dice_provider.dart'};

Map<String, String> _sources() => {
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
        f.path.replaceAll('\\', '/'): f.readAsStringSync(),
    };

void main() {
  final src = _sources();

  test('DiceService si crea solo nel servizio e nel suo provider', () {
    final bad = [
      for (final MapEntry(:key, :value) in src.entries)
        if (!_core.contains(key) && RegExp(r'DiceService\(\s*[\)r]').hasMatch(value)) key,
    ];
    expect(bad, isEmpty, reason: 'tirano senza seguire Torre > Gameplay: usare rollDice o rollsWithRealDice');
  });

  test('chi tira con diceServiceProvider passa dall\'unico punto (rollsWithRealDice)', () {
    final bad = [
      for (final MapEntry(:key, :value) in src.entries)
        if (!_core.contains(key) && key != _home && value.contains('diceServiceProvider') && !value.contains('rollsWithRealDice(')) key,
    ];
    expect(bad, isEmpty);
    expect(src[_home], contains('bool rollsWithRealDice(WidgetRef ref)'));
  });

  test('il pop-up del dado vero si apre solo dall\'unico punto', () {
    final bad = [
      for (final MapEntry(:key, :value) in src.entries)
        if (key != _home && !key.endsWith('manual_roll_popup.dart') && value.contains('showManualRollPopup(')) key,
    ];
    expect(bad, isEmpty);
  });

  test('pulsanti controllati: tutti passano da rollDice o da rollsWithRealDice', () {
    for (final f in [
      'lib/features/settings/presentation/widgets/gameplay/dice_test_section.dart', // Torre > Gameplay > Prova dei dadi
      'lib/features/settings/presentation/pages/developer_page.dart', // prototipo dei dadi 3D
    ]) {
      expect(src[f], contains('rollDice('), reason: f);
    }
    // Carta di un incantesimo: Tira danni, Tira cura, Tira PF temporanei.
    expect(src['lib/compendium/presentation/spell/spell_roll_section.dart'], contains('rollsWithRealDice(ref)'));
  });

  test('Manuale: gruppi di dadi in ordine, il totale scritto + numero fisso e modificatore', () {
    const a = SpellAction(
      spell: 'SPL000',
      batch: 1,
      count: 3,
      rolls: [SpellRollSpec(kind: SpellRollKind.damage, dice: SpellDice(1, 4, 1))],
    );
    final plan = planSpellRoll(a, 1);
    expect(spellDiceGroups(a, plan, kinds: {SpellRollKind.damage}), [(1, 4), (1, 4), (1, 4)]);
    final r = rollSpell(a, plan, kinds: {SpellRollKind.damage}, die: (_) => throw StateError('niente dadi dell\'app'), manualTotals: [4, 2, 3]);
    expect(r.total, 4 + 2 + 3 + 3);
    expect(r.parts.first.manualCount, 1);
    // Senza totali scritti: come prima (dadi dell'app).
    expect(rollSpell(a, plan, kinds: {SpellRollKind.damage}, die: (_) => 2).total, 9);
  });
}
