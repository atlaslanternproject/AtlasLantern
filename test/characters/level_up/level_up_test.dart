// SALI DI LIVELLO — le 12 classi dal 1º al 20º livello (30/12/2026): a ogni livello le scelte sono
// completabili, i conti sono quelli delle tabelle SRD, il personaggio si salva e si rilegge uguale.
// Poi i casi particolari: sottoclasse, talenti, doni epici, sostituzioni, libro, suppliche.
// Se fallisce: lib/features/characters/domain/level_up/.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_build_check.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_scores.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_result.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_slots.dart';
import 'package:atlaslantern_flutter/features/characters/domain/level_up/level_up_view.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_casting.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_features.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_numbers.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_spells.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import '../sheet/sheet_helpers.dart';
import 'level_helpers.dart';

late CreationCatalog _srd;
CharacterBase _start(String cls) => savedFrom(readyDraft(cls), _srd).base;
CharacterBase _at(String cls, int level) {
  var b = _start(cls);
  while (b.build.level < level) {
    b = levelUp(b, _srd);
  }
  return b;
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  for (final r in readyCharacters()) {
    test('${r.id}: dal 1º al 20º livello', () {
      var b = _start(r.id);
      final data = _srd.classData(r.id)!;
      for (var level = 2; level <= 20; level++) {
        final before = b;
        b = levelUp(b, _srd);
        final why = '${r.id} livello $level', build = b.build, pick = build.classes.single;
        expect(build.level, level, reason: why);
        expect(pick.hp.length, level, reason: why);
        expect(buildProblems(build), isEmpty, reason: why);
        final again = decodeCharacter('a', encodeCharacter(Character(id: 'a', base: b)));
        expect(encodeCharacter(again), encodeCharacter(Character(id: 'a', base: b)), reason: why);
        expect(build.spells.cantrips.length, cantripsKnown(data, level), reason: why);
        expect(build.spells.prepared.length, preparedSpells(data, level), reason: why);
        expect({...build.spells.prepared}.length, build.spells.prepared.length, reason: why);
        if (data.spellcasting?.spellbook != null) {
          expect(build.spells.book.length, spellbookSpells(data, level) + (level < 3 ? 0 : 2 + ((level - 3) ~/ 2).clamp(0, 7)), reason: why);
        }
        final slots = sheetSlots(b, _srd);
        expect(slots.isEmpty ? List.filled(9, 0) : slots.single.counts, spellSlotsAt(data, level), reason: why);
        for (final ch in data.choices.where((c) => c.stored && c.featCategory == null)) {
          expect(pick.choices[classChoiceKey(ch)]?.length ?? 0, choiceCountAt(data, ch, level), reason: '$why ${classChoiceKey(ch)}');
        }
        if (level >= 3) expect(pick.subclass, isNotNull, reason: why);
        // Punti ferita: valore fisso + Costituzione per ogni livello, più specie e talenti.
        final con = abilityModifier(finalAbilities(b)[Ast.con]!);
        final species = speciesHpBonus(_srd.speciesData(build.species!.id)!, level);
        expect(sheetNumbers(Character(id: 'a', base: b), _srd).hp!.value, fixedMaxHitPoints(data.hitDie, con, level) + species + (r.id == 'CLS011' && level >= 3 ? level : 0), reason: why);
        // Niente di ciò che c'era sparisce.
        expect(build.feats.length, greaterThanOrEqualTo(before.build.feats.length), reason: why);
        expect(sheetFeatureGroups(b, _srd).expand((g) => g.features).length, greaterThanOrEqualTo(sheetFeatureGroups(before, _srd).expand((g) => g.features).length), reason: why);
      }
      expect(canLevelUp(b), isFalse);
    });
  }

  test('sottoclasse al 3º livello: se si cambia, spariscono le sue scelte', () {
    final v = levelView(_at('CLS010', 2), _srd);
    expect(v.choice('subclass')!.from, ['SCL010']);
    final chosen = complete(v);
    expect(chosen.draft.picks('sub.huntersPrey_3'), hasLength(1));
    expect(pick(chosen, 'subclass', const []).draft.choices, isEmpty);
  });

  test('4º livello: +2, oppure +1 e +1, oppure un altro talento con i suoi requisiti', () {
    final b = _at('CLS005', 3);
    var v = pick(levelView(b, _srd), 'feat', ['TLN009']);
    final from = v.choice('feat')!.from;
    expect(from, containsAll(['TLN009', 'TLN001']));
    expect(from, isNot(contains('TLN029')), reason: 'i doni epici dal 19º');
    for (final (picks, ok) in [(['AST001'], false), (['AST001', 'AST001'], true), (['AST001', 'AST003'], true)]) {
      expect(LevelUpView(v.draft.withPicks('feat.abilities', picks), _srd, b).choiceDone(v.choice('feat.abilities')!), ok);
    }
    v = LevelUpView(v.draft.withPicks('feat.abilities', ['AST003', 'AST003']), _srd, b);
    final after = result(v);
    expect(finalAbilities(after)[Ast.con], finalAbilities(b)[Ast.con]! + 2);
    expect(after.build.feats.last.level, 4);
  });

  test('Barbaro e Monaco al 20º: +4 a due punteggi', () {
    for (final (cls, up) in [('CLS001', [Ast.str, Ast.con]), ('CLS008', [Ast.dex, Ast.wis])]) {
      final before = _at(cls, 19), after = levelUp(before, _srd);
      for (final a in Ast.values) {
        final was = finalAbilities(before)[a]!;
        expect(finalAbilities(after)[a], up.contains(a) ? (was + 4).clamp(was, 25) : was, reason: '$cls ${a.code}');
      }
    }
  });

  test('dono epico: il punteggio può passare 20', () {
    final b = _at('CLS005', 18);
    final top = b.copyWith(abilities: {...b.abilities, Ast.str: 20});
    var v = pick(levelView(top, _srd), 'feat', ['TLN034']);
    v = complete(pick(v, 'feat.abilities', ['AST001']));
    expect(finalAbilities(result(v))[Ast.str], 21);
  });

  test('Warlock: sostituire un incantesimo, un trucchetto e una supplica', () {
    final b = _at('CLS012', 5);
    var v = levelView(b, _srd);
    expect([for (final s in v.swaps) s.slot], ['prepared', 'cantrips', 'class.eldritchInvocations_1']);
    final gone = b.build.spells.prepared.first;
    v = pick(v, outSlot('prepared'), [gone]);
    final into = v.choice(inSlot('prepared'))!;
    expect(into.from, isNot(contains(gone)));
    expect(v.missing, contains(into));
    final out = result(complete(v)).build.spells.prepared;
    expect(out, isNot(contains(gone)));
    expect(out.length, preparedSpells(_srd.classData('CLS012')!, 6));
    // Una supplica che serve a un'altra non si lascia.
    final pact = b.copyWith(build: CharacterBuild(classes: [
      ClassPick('CLS012', level: 5, subclass: 'SCL012', hp: b.build.classes.single.hp, choices: const {'eldritchInvocations_1': ['pactOfTheBlade', 'thirstingBlade', 'devilsSight']}),
    ]));
    expect(levelView(pact, _srd).swaps.singleWhere((s) => s.choice != null).owned, ['thirstingBlade', 'devilsSight']);
  });

  test('supplica legata a un trucchetto e supplica che dà un talento', () {
    var v = levelView(_start('CLS012'), _srd);
    final slot = v.choices.firstWhere((c) => c.id.startsWith('class.')).id;
    v = pick(v, slot, ['agonizingBlast', 'lessonsOfTheFirstOnes']);
    expect(v.choice('class.agonizingBlast_1_cantrip')!.from, isNotEmpty);
    v = complete(pick(v, 'lesson', ['TLN005']));
    final b = result(v).build;
    expect(b.classes.single.choices['agonizingBlast_1_cantrip'], hasLength(1));
    expect(b.feats.last.id, 'TLN005');
  });

  test('Paladino al 2º: un talento di stile oppure Guerriero benedetto con due trucchetti da chierico', () {
    var v = levelView(_start('CLS009'), _srd);
    expect(v.choice('class.fightingStyle_2')!.from, containsAll(['TLN028', 'blessedWarrior']));
    v = pick(v, 'class.fightingStyle_2', ['blessedWarrior']);
    expect(v.choice('class.blessedWarrior_2_cantrip')!.count, 2);
    final b = result(complete(v));
    expect(b.build.classes.single.choices['fightingStyle_2'], ['blessedWarrior']);
    expect(sheetSpells(b, _srd).of(SpellState.cantrip), hasLength(2));
  });

  test('Bardo al 10º: i preparati anche dalle liste di chierico, druido e mago', () {
    bool foreign(int level) {
      final v = levelView(_at('CLS002', level - 1), _srd);
      return v.choice('prepared')!.from.any((x) => !(_srd.byId[x]!.data['classes']! as List).contains('bard'));
    }

    expect(foreign(9), isFalse);
    expect(foreign(10), isTrue);
  });

  test('Mago: i preparati si scelgono dal libro, anche fra le pagine appena aggiunte', () {
    final b = _start('CLS007');
    var v = levelView(b, _srd);
    final book = v.choice('book')!;
    expect(book.count, 2);
    v = pick(v, 'book', v.freeOf(book).take(2).toList());
    expect(v.choice('prepared')!.from, containsAll(v.draft.book));
    expect(v.choice('prepared')!.from.every([...b.build.spells.book, ...v.draft.book].contains), isTrue);
  });

  test('il dado tirato si salva; un personaggio fuori dalle regole resta com\'è', () {
    final b = _at('CLS012', 4);
    expect(levelUp(b, _srd, die: 1).build.classes.single.hp.last, 1);
    // Un incantesimo in più e il talento del 4º livello mancante: si sale lo stesso.
    final extra = _srd.spells(1, list: 'warlock').firstWhere((x) => !b.build.spells.prepared.contains(x));
    final odd = b.copyWith(build: CharacterBuild(
      species: b.build.species, background: b.build.background, languages: b.build.languages, classes: b.build.classes,
      feats: [for (final f in b.build.feats) if (f.id != 'TLN009') f],
      spells: SpellPicks(cantrips: b.build.spells.cantrips, prepared: [...b.build.spells.prepared, extra]),
    ));
    final after = levelUp(odd, _srd);
    expect(after.build.spells.prepared.length, preparedSpells(_srd.classData('CLS012')!, 5) + 1);
    expect(after.build.feats.length, odd.build.feats.length);
  });
}
