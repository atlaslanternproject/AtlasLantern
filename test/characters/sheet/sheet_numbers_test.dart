// SCHEDA — numeri e "Perché?" (30/12/2026): per le 12 classi la scheda dà gli stessi PF, CA,
// Iniziativa e Velocità della creazione; poi i livelli dopo il primo, l'armatura che si ha addosso,
// abilità, tiri salvezza, sensi, e i personaggi incompleti. Ogni somma dei passaggi è il numero.
// Se fallisce: lib/features/characters/domain/numbers/ o domain/sheet/.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_scores.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_numbers.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_skills.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_numbers.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;
final _scores = {Ast.str: 10, Ast.dex: 14, Ast.con: 14, Ast.int_: 12, Ast.wis: 13, Ast.cha: 15};

Character _c(CharacterBuild b, {Map<String, InventoryItem> items = const {}, Map<Ast, int>? scores}) =>
    Character(id: 'a', base: CharacterBase(name: 'Prova', abilities: scores ?? _scores, build: b), play: PlayState(items: items));
InventoryItem _item(String id, {String? inside}) => InventoryItem(entry: EntryInstance(ref: id, refVersion: 1), containerId: inside);
int _sum(Explained<int> e) => e.steps.fold(0, (n, s) => n + s.value);
SheetCheck<Abl> _skill(SheetSkills s, Abl a) => s.skills.firstWhere((x) => x.of == a);
SheetCheck<Ast> _save(SheetSkills s, Ast a) => s.saves.firstWhere((x) => x.of == a);
String _armor(String kind, int base) =>
    _srd.byId.values.firstWhere((e) => e.data['category'] == 'armor' && e.data['armorCategory'] == kind && (kind == 'shield' || e.data['acBase'] == base)).id;

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  test('12 classi: stessi numeri della creazione dopo salvataggio e rilettura', () {
    for (final r in readyCharacters()) {
      final d = readyDraft(r.id);
      final want = creationNumbers(CreationView(d, _srd)), got = sheetNumbers(savedFrom(d, _srd), _srd);
      expect([got.hp!.value, got.ac!.value, got.initiative!.value, got.speed!.value], [want.hp!.value, want.ac!.value, want.initiative!.value, want.speed!.value], reason: r.id);
      for (final e in [got.hp!, got.ac!, got.initiative!, got.speed!]) {
        expect(_sum(e), e.value);
      }
    }
  });

  test('PF ai livelli dopo il primo: valori salvati, valore fisso se mancano, minimo 1 per livello', () {
    int hp(ClassPick p, {int con = 14}) => sheetNumbers(_c(CharacterBuild(classes: [p]), scores: {..._scores, Ast.con: con}), _srd).hp!.value;
    expect(hp(const ClassPick('CLS012', level: 5, hp: [8, 5, 5, 5, 5])), 38);
    expect(hp(const ClassPick('CLS012', level: 5, hp: [8])), 38, reason: 'd8: valore fisso 5');
    expect(hp(const ClassPick('CLS012', level: 3, hp: [8, 1, 3]), con: 6), 6 + 1 + 1);
    final e = sheetNumbers(_c(const CharacterBuild(classes: [ClassPick('CLS012', level: 5, hp: [8, 5, 5, 5, 5])])), _srd).hp!;
    expect(e.steps.map((s) => s.code), ['hitDie', 'laterDice', 'abilityLevels']);
    expect(_sum(e), e.value);
  });

  test("CA: conta l'armatura addosso, non quella nello zaino, e solo con l'addestramento", () {
    final leather = _armor('light', 11), plate = _armor('heavy', 18), shield = _armor('shield', 0);
    int ac(String cls, Map<String, InventoryItem> items) => sheetNumbers(_c(CharacterBuild(classes: [ClassPick(cls)]), items: items), _srd).ac!.value;
    expect(ac('CLS005', const {}), 12);
    expect(ac('CLS005', {'a': _item(leather)}), 13);
    expect(ac('CLS005', {'a': _item(plate), 'b': _item(shield)}), 20);
    expect(ac('CLS005', {'z': _item('OBJ001'), 'a': _item(plate, inside: 'z')}), 12);
    expect(ac('CLS007', {'a': _item(plate), 'b': _item(shield)}), 12, reason: 'il Mago non ha addestramento');
  });

  test('abilità, Maestria, tiri salvezza e Percezione passiva dal livello', () {
    final s = sheetSkills(
        _c(const CharacterBuild(
          background: BackgroundPick('BCK001'),
          species: SpeciesPick('SPC003', option: 'drow', skill: 'ABL013'),
          classes: [ClassPick('CLS006', level: 5, skills: ['ABL005', 'ABL001'], choices: {'expertise_1': ['ABL005', 'ABL013']})],
        )).base,
        _srd);
    expect(_skill(s, Abl.stealth).bonus.value, 2 + 6);
    expect(_skill(s, Abl.stealth).expertise, isTrue);
    expect(_skill(s, Abl.acrobatics).bonus.value, 2 + 3);
    expect(_skill(s, Abl.insight).proficient, isTrue, reason: 'dal background');
    expect(_skill(s, Abl.arcana).bonus.value, 1);
    expect(s.passivePerception.value, 10 + 1 + 6);
    expect(_save(s, Ast.dex).bonus.value, 5);
    expect(_save(s, Ast.con).bonus.value, 2);
    for (final x in [...s.skills, ...s.saves]) {
      expect(_sum(x.bonus), x.bonus.value);
    }
  });

  test('Taumaturgo: Saggezza ad Arcano e Religione, almeno +1', () {
    SheetSkills at(int wis) => sheetSkills(
        _c(const CharacterBuild(classes: [ClassPick('CLS003', choices: {'divineOrder_1': ['thaumaturge']})]), scores: {..._scores, Ast.wis: wis}).base, _srd);
    expect(_skill(at(16), Abl.religion).bonus.value, 1 + 3);
    expect(_skill(at(8), Abl.arcana).bonus.value, 1 + 1);
    expect(_skill(at(16), Abl.nature).bonus.value, 1);
  });

  test('sensi, lingue e resistenze', () {
    final t = sheetSenses(_c(const CharacterBuild(species: SpeciesPick('SPC009', option: 'infernal'), languages: ['LNG001'], classes: [ClassPick('CLS004')])).base, _srd);
    expect((t.darkvision, t.tremorsense), (60, null));
    expect(t.languages, ['LNG001', 'LNG013']);
    expect(t.resistances.map((d) => d.code), ['DMG004']);
    expect(sheetSenses(_c(const CharacterBuild(species: SpeciesPick('SPC003', option: 'drow'))).base, _srd).darkvision, 120);
  });

  test('punteggio spiegato: background, talenti, limite 20 e correzione a mano', () {
    const b = CharacterBuild(
      background: BackgroundPick('BCK001', increase: {'AST006': 2, 'AST005': 1}),
      feats: [FeatPick('TLN009', choices: {'abilities': ['AST006', 'AST006']})],
      overrides: [BaseOverride('abilities.AST001', 18)],
    );
    final base = _c(b, scores: {..._scores, Ast.cha: 17}).base;
    for (final a in Ast.values) {
      final e = abilityExplained(base, a);
      expect(e.value, finalAbilities(base)[a]);
      expect(_sum(e), e.value);
    }
    expect(abilityExplained(base, Ast.cha).steps.map((s) => s.code), ['scoreStart', 'entry', 'entry', 'scoreMax']);
    expect(abilityExplained(base, Ast.str).steps.last.code, 'scoreFixed');
  });

  test('modulo breve e classe non visibile: nessun numero inventato', () {
    final old = sheetNumbers(_c(const CharacterBuild()), _srd);
    expect((old.hp, old.ac, old.speed), (null, null, null));
    expect(old.initiative!.value, 2);
    final gone = sheetNumbers(_c(const CharacterBuild(classes: [ClassPick('CLS005'), ClassPick('CLS900')])), _srd);
    expect((gone.hp, gone.ac), (null, null));
    expect(sheetSkills(const CharacterBase(name: 'Bram'), _srd).skills.every((s) => !s.proficient && s.bonus.value == 0), isTrue);
  });

  test('privilegi che cambiano un numero (REG066), con i passaggi', () {
    Character k(String id, int level, {String? sub, Map<Ast, int>? scores, Map<String, InventoryItem> items = const {}}) =>
        _c(CharacterBuild(species: const SpeciesPick('SPC006'), classes: [ClassPick(id, level: level, subclass: sub)]), scores: scores, items: items);
    int speed(Character c) => sheetNumbers(c, _srd).speed!.value;
    final base = speed(k('CLS001', 4));
    expect(speed(k('CLS001', 5)), base + 10);
    expect(speed(k('CLS001', 5, items: {'a': _item(_armor('heavy', 14))})), base + 10, reason: 'il Barbaro non è addestrato: la CA mostrata è senza');
    expect(speed(k('CLS010', 6)), base + 10);
    expect([for (final l in [1, 2, 6, 10, 14, 18]) speed(k('CLS008', l))], [for (final n in [0, 10, 15, 20, 25, 30]) base + n]);
    // Stregone draconico: PF + livello, CA 10 + Destrezza + Carisma.
    final plain = sheetNumbers(k('CLS011', 5), _srd), dragon = sheetNumbers(k('CLS011', 5, sub: 'SCL011'), _srd);
    expect(dragon.hp!.value, plain.hp!.value + 5);
    expect((plain.ac!.value, dragon.ac!.value), (12, 14));
    expect(_sum(dragon.hp!), dragon.hp!.value);
    // Factotum: metà competenza solo dove manca.
    final bard = sheetSkills(k('CLS002', 5).base, _srd);
    expect(_skill(bard, Abl.arcana).bonus.value, 1 + 1);
    expect(_skill(sheetSkills(k('CLS002', 1).base, _srd), Abl.arcana).bonus.value, 1);
    // Tiri salvezza.
    final monk = sheetSkills(k('CLS008', 14).base, _srd), thief = sheetSkills(k('CLS006', 15).base, _srd);
    expect(monk.saves.every((s) => s.proficient), isTrue);
    expect({for (final s in thief.saves) if (s.proficient) s.of}, {Ast.dex, Ast.int_, Ast.wis, Ast.cha});
    final pal = sheetSkills(k('CLS009', 6).base, _srd);
    expect(_save(pal, Ast.str).bonus.value, 0 + 2);
    expect(_save(sheetSkills(k('CLS009', 6, scores: {..._scores, Ast.cha: 8}).base, _srd), Ast.str).bonus.value, 1, reason: 'minimo +1');
  });

  test('aumenti del 20º livello: +4 fino a 25, spiegati', () {
    const b = CharacterBuild(classes: [ClassPick('CLS001', level: 20, choices: {classIncreaseKey: ['AST001', 'AST001', 'AST001', 'AST001'], classIncreaseMaxKey: ['25']})]);
    for (final (from, to) in [(18, 22), (20, 24), (23, 25)]) {
      final base = _c(b, scores: {..._scores, Ast.str: from}).base;
      expect(finalAbilities(base)[Ast.str], to);
      final e = abilityExplained(base, Ast.str);
      expect((e.value, _sum(e)), (to, to));
    }
  });
}
