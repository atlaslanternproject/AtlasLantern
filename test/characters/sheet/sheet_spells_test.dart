// SCHEDA — incantesimi del personaggio: stato, provenienza e numeri (30/12/2026). Casi: Warlock e
// Mago nati con la creazione e riletti dal codec, Iniziato alla magia, specie con incantesimi per
// livello, sottoclasse, opzioni (Patto del tomo e della catena), voce non più visibile, modulo breve.
// Se fallisce: lib/features/characters/domain/sheet/sheet_spells.dart o sheet_casting.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_casting.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_spells.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;

CharacterBase _base(CharacterBuild b, {Map<Ast, int>? scores}) => CharacterBase(name: 'Prova', abilities: scores ?? {for (final a in Ast.values) a: 10}, build: b);
List<String> _ids(SheetSpells s, SpellState state) => [for (final x in s.of(state)) x.id];
SpellOrigin _from(SheetSpells s, String id) => s.all.firstWhere((x) => x.id == id).sources.single.origin;

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  test('tutte le 12 classi: ogni incantesimo della bozza è nella scheda dopo la rilettura', () {
    for (final r in readyCharacters()) {
      final d = readyDraft(r.id);
      final s = sheetSpells(savedFrom(d, _srd).base, _srd);
      expect(_ids(s, SpellState.cantrip), containsAll(d.cantrips), reason: r.id);
      // Un preparato che arriva anche da un'altra fonte passa fra i "sempre preparati".
      expect([..._ids(s, SpellState.prepared), ..._ids(s, SpellState.always)], containsAll(d.prepared), reason: r.id);
      expect([for (final x in s.book) x.id], containsAll(d.book), reason: r.id);
      expect(s.hasBook, r.id == 'CLS007', reason: r.id);
      expect(s.all.every((x) => x.entry != null && x.sources.isNotEmpty), isTrue, reason: r.id);
    }
  });

  test('Mago: i preparati non si ripetono fra quelli del libro da preparare', () {
    final d = readyDraft('CLS007');
    final s = sheetSpells(savedFrom(d, _srd).base, _srd);
    expect(_ids(s, SpellState.book).toSet(), d.book.toSet().difference(d.prepared.toSet()));
    expect(s.book, hasLength(6));
  });

  test('specie: arrivano al loro livello, con la provenienza', () {
    SheetSpells at(int level) => sheetSpells(
        _base(CharacterBuild(species: const SpeciesPick('SPC009', option: 'abyssal', spellAbility: 'AST006'), classes: [ClassPick('CLS005', level: level)])), _srd);
    expect(_ids(at(1), SpellState.cantrip), unorderedEquals(['CAN033', 'CAN030']));
    expect(_ids(at(1), SpellState.always), isEmpty);
    expect(_ids(at(5), SpellState.always), unorderedEquals(['SPL049', 'SPL074']));
    expect(_from(at(5), 'SPL074'), SpellOrigin.specie);
  });

  test('sottoclasse, suppliche, privilegi e talenti', () {
    final s = sheetSpells(
        _base(const CharacterBuild(classes: [
          ClassPick('CLS012', level: 5, subclass: 'SCL012', choices: {
            'eldritchInvocations_1': ['pactOfTheTome', 'pactOfTheChain'],
            'pactOfTheTome_1_cantrip': ['CAN005'],
            'pactOfTheTome_1_spell_1': ['SPL030'],
          }),
        ], feats: [
          FeatPick('TLN048', source: FeatSource.background, choices: {'spellList': ['wizard'], 'spellAbility': ['AST004'], 'cantrips': ['CAN020'], 'spell': ['SPL041']}),
        ])),
        _srd);
    expect(_from(s, 'SPL014'), SpellOrigin.sottoclasse);
    expect(_from(s, 'SPL162'), SpellOrigin.sottoclasse);
    expect(s.all.any((x) => x.id == 'SPL214'), isFalse, reason: 'arriva al 7° livello');
    expect(_from(s, 'SPL062'), SpellOrigin.supplica);
    expect(_from(s, 'CAN005'), SpellOrigin.supplica);
    expect(_from(s, 'SPL030'), SpellOrigin.supplica);
    expect(_from(s, 'SPL041'), SpellOrigin.talento);
    expect(_ids(s, SpellState.cantrip), unorderedEquals(['CAN005', 'CAN020']));
    final druid = sheetSpells(_base(const CharacterBuild(classes: [ClassPick('CLS004')])), _srd);
    expect(_from(druid, 'SPL039'), SpellOrigin.privilegio);
    final land = sheetSpells(_base(const CharacterBuild(classes: [ClassPick('CLS004', level: 3, subclass: 'SCL004', choices: {'circleOfTheLandSpells_3': ['arid']})])), _srd);
    expect(_from(land, 'SPL118'), SpellOrigin.sottoclasse);
    expect(land.all.any((x) => x.id == 'SPL037'), isFalse, reason: 'altra terra');
  });

  test('una voce non più visibile resta, segnata; lo stesso incantesimo da due parti è una riga', () {
    final s = sheetSpells(
        _base(const CharacterBuild(
            classes: [ClassPick('CLS012')],
            spells: SpellPicks(cantrips: ['CAN900'], prepared: ['SPL900', 'SPL041']),
            feats: [FeatPick('TLN048', choices: {'spell': ['SPL041']})])),
        _srd);
    expect(s.all.where((x) => x.entry == null).map((x) => x.id), unorderedEquals(['CAN900', 'SPL900']));
    expect(_ids(s, SpellState.cantrip), ['CAN900']);
    final twice = s.all.where((x) => x.id == 'SPL041').single;
    expect(twice.state, SpellState.always);
    expect({for (final x in twice.sources) x.origin}, {SpellOrigin.aggiunto, SpellOrigin.talento}, reason: 'fuori dalla lista della classe');
  });

  test('CD, attacco e slot dal livello salvato', () {
    final scores = {for (final a in Ast.values) a: 10, Ast.cha: 18, Ast.int_: 14};
    final warlock = _base(const CharacterBuild(classes: [ClassPick('CLS012', level: 5)]), scores: scores);
    final c = castingNumbers(warlock, _srd).single;
    expect((c.dc.value, c.attack.value), (15, 7));
    expect(c.dc.steps.fold<int>(0, (n, s) => n + s.value), c.dc.value);
    expect(c.attack.steps.fold<int>(0, (n, s) => n + s.value), c.attack.value);
    final pact = sheetSlots(warlock, _srd).single;
    expect(pact.pact, isTrue);
    expect(pact.counts, [0, 0, 2, 0, 0, 0, 0, 0, 0]);
    final wizard = sheetSlots(_base(const CharacterBuild(classes: [ClassPick('CLS007', level: 5)])), _srd).single;
    expect(wizard.pact, isFalse);
    expect(wizard.counts, [4, 3, 2, 0, 0, 0, 0, 0, 0]);
    expect(sheetSlots(_base(const CharacterBuild(classes: [ClassPick('CLS005')])), _srd), isEmpty);
  });

  test('modulo breve: nessuna classe, nessun numero inventato', () {
    const old = CharacterBase(name: 'Bram');
    expect(sheetSpells(old, _srd).all, isEmpty);
    expect(castingNumbers(old, _srd), isEmpty);
    expect(sheetSlots(old, _srd), isEmpty);
    expect(sheetLevel(old), isNull);
  });
}
