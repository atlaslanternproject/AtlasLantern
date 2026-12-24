// "Tira dalla carta" (24/12/2026): dadi per slot e livello, raggi e dardi, più tipi di
// danno, modificatore scritto a mano, metà con tiro salvezza riuscito, critico solo con
// tiro per colpire, trucchetti che crescono (REG059). Dadi fissi: ogni dado esce 1, poi 2…
// Se fallisce: lib/rules/incantesimi/spell_roll.dart.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  final bySpell = {
    for (final e in packEntries('spell_actions_srd.json', spellActionType))
      e.data['spell']! as String: SpellAction.fromData(e.data)!,
  };
  SpellAction a(String id) => bySpell[id]!;
  String dice(SpellRollPlan p) => p.rolls.map((r) => '${r.dice}').join(' ');
  int Function(int) fixed(int v) => (_) => v;

  test('trucchetti: Dardo di fuoco 2d10 al 5º, Deflagrazione occulta 3 raggi all\'11º', () {
    expect(dice(planSpellRoll(a('CAN005'), 4)), '1d10');
    expect(dice(planSpellRoll(a('CAN005'), 5)), '2d10');
    expect(dice(planSpellRoll(a('CAN005'), 17)), '4d10');
    final eb = planSpellRoll(a('CAN006'), 11);
    expect([eb.instances, dice(eb)], [3, '1d10']);
  });

  test('slot superiore: Dardo incantato 5 dardi 1d4+1 allo slot 3; Raggio rovente 5 raggi allo slot 4', () {
    final mm = planSpellRoll(a('SPL018'), 3);
    expect([mm.instances, dice(mm)], [5, '1d4+1']);
    final r = rollSpell(a('SPL018'), mm, kinds: {SpellRollKind.damage}, die: fixed(4));
    expect(r.total, 25);
    expect(planSpellRoll(a('SPL107'), 4).instances, 5);
  });

  test('Palla di fuoco: 10d6 allo slot 5, metà se il tiro salvezza riesce, niente critico', () {
    final plan = planSpellRoll(a('SPL162'), 5);
    expect(dice(plan), '10d6');
    final r = rollSpell(a('SPL162'), plan, kinds: {SpellRollKind.damage}, die: fixed(3), critical: {0});
    expect([r.total, r.onSuccessfulSave, r.critical], [30, 15, false]);
    final odd = rollSpell(a('SPL162'), planSpellRoll(a('SPL162'), 3), kinds: {SpellRollKind.damage}, die: fixed(1));
    expect([odd.total, odd.onSuccessfulSave], [8, 4]);
  });

  test('Colpo infuocato: due tipi di danno, entrambi crescono', () {
    final plan = planSpellRoll(a('SPL225'), 6);
    expect(dice(plan), '6d6 6d6');
    final r = rollSpell(a('SPL225'), plan, kinds: {SpellRollKind.damage}, die: fixed(2));
    expect(r.totals, {'DMG004': 12, 'DMG011': 12});
  });

  test('Cura ferite: modificatore scritto a mano, mai inventato', () {
    final plan = planSpellRoll(a('SPL017'), 2);
    expect(dice(plan), '4d8');
    expect(() => rollSpell(a('SPL017'), plan, kinds: {SpellRollKind.heal}, die: fixed(5)), throwsA(isA<MissingSpellModifier>()));
    final r = rollSpell(a('SPL017'), plan, kinds: {SpellRollKind.heal}, die: fixed(5), mod: 3);
    expect([r.total, r.parts.single.mod], [23, 3]);
  });

  test('Arma spirituale: critico raddoppia i dadi, non il modificatore; slot 4 → 3d8', () {
    expect(dice(planSpellRoll(a('SPL071'), 4)), '3d8');
    final r = rollSpell(a('SPL071'), planSpellRoll(a('SPL071'), 2), kinds: {SpellRollKind.damage}, die: fixed(8), mod: 4, critical: {0});
    expect([r.parts.single.values.length, r.total, r.critical], [2, 20, true]);
  });

  test('Raggio rovente: critico raggio per raggio; Dardo incantato mai critico', () {
    final sr = rollSpell(a('SPL107'), planSpellRoll(a('SPL107'), 2), kinds: {SpellRollKind.damage}, die: fixed(1), critical: {1});
    expect([for (final p in sr.parts) p.values.length], [2, 4, 2]);
    expect([for (final p in sr.parts) p.critical], [false, true, false]);
    final mm = rollSpell(a('SPL018'), planSpellRoll(a('SPL018'), 1), kinds: {SpellRollKind.damage}, die: fixed(1), critical: {0, 1, 2});
    expect(mm.critical, isFalse);
  });

  test('danni aggiunti a un colpo: critico per Sortilegio, Marchio, Favore divino, punizioni e Scagliare maledizione', () {
    for (final id in ['SPL059', 'SPL036', 'SPL024', 'SPL045', 'SPL105', 'SPL174']) {
      expect(a(id).canCrit, isTrue, reason: id);
      final r = rollSpell(a(id), planSpellRoll(a(id), 5), kinds: {SpellRollKind.damage}, die: fixed(1), critical: {0});
      expect(r.critical, isTrue, reason: id);
    }
    expect(a('SPL162').canCrit, isFalse);
  });

  test('si ripete nei turni: tolto dove si ripete solo il tiro salvezza, aggiunto dove il testo lo dice', () {
    bool pt(String id) => a(id).rolls.any((r) => r.perTurn);
    for (final id in ['SPL230', 'SPL331', 'SPL174', 'SPL108']) {
      expect(pt(id), isFalse, reason: id);
    }
    for (final id in ['SPL270', 'SPL272', 'SPL111', 'SPL282', 'CAN021', 'SPL091', 'SPL081']) {
      expect(pt(id), isTrue, reason: id);
    }
    expect(a('SPL305').rolls.every((r) => r.perTurn), isTrue, reason: 'Evoca celestiale: danni e cura');
  });

  test('danni a una condizione: Parola del potere uccidere, Porta dimensionale, Fondersi nella pietra, Costrizione, Sogno', () {
    expect([a('SPL350').trigger, a('SPL205').trigger, a('SPL145').trigger, a('SPL232').trigger, a('SPL264').trigger], spellTriggers);
  });

  test('Vita falsata: PF temporanei 2d4+4, +5 per slot sopra il 1º', () {
    expect(dice(planSpellRoll(a('SPL064'), 3)), '2d4+14');
  });

  test('Bagliore lunare: danni che si ripetono nei turni', () {
    final r = rollSpell(a('SPL073'), planSpellRoll(a('SPL073'), 2), kinds: {SpellRollKind.damage}, die: fixed(1));
    expect(r.parts.single.spec.perTurn, isTrue);
  });
}
