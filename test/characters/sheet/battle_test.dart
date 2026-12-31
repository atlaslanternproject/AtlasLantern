// SCHEDA — armatura indossata, attacchi della Battaglia e cambio dei preparati (31/12/2026).
// Se fallisce: domain/worn_items.dart, domain/sheet/sheet_attacks.dart, domain/prepare_spells.dart e
// presentation/sheet/battle/. Solo voci SRD; numeri contati a mano.
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/prepare_spells.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_attacks.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_numbers.dart';
import 'package:atlaslantern_flutter/features/characters/domain/worn_items.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import '../page_harness.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;
late Map<String, SpellAction> _actions;
Finder _k(String key) => find.byKey(Key(key));

String _id(String slug) => _srd.byId.values.firstWhere((e) => e.slug == slug).id;

Character _hero(String cls, {int level = 1, Map<Ast, int> scores = const {}, Map<String, String> items = const {}, SpellPicks spells = const SpellPicks(), List<FeatPick> feats = const []}) => Character(
      id: 'a',
      base: CharacterBase(
        name: 'Prova',
        abilities: {for (final a in Ast.values) a: scores[a] ?? 10},
        build: CharacterBuild(classes: [ClassPick(cls, level: level)], spells: spells, feats: feats),
      ),
      play: PlayState(items: {for (final MapEntry(:key, :value) in items.entries) key: InventoryItem(entry: EntryInstance(ref: _id(value), refVersion: 1))}),
    );

Character _wear(Character c, String id, [bool on = true]) => wearItem(c, id, on: on, lookup: (id) => _srd.byId[id]);
int _ac(Character c) => sheetNumbers(c, _srd).ac!.value;
SheetAttack _attack(Character c, String id) => sheetAttacks(c, _srd, _actions).firstWhere((a) => a.id == id);

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(_k(key));
  await t.pumpAndSettle();
  await t.tap(_k(key));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    _srd = await srdCatalog();
    _actions = {for (final e in _srd.byId.values) if (e.type == spellActionType) ...{for (final a in [?SpellAction.fromData(e.data)]) a.spell: a}};
  });

  group('indossato', () {
    final gear = {'chain00000': 'armor.chain_mail', 'leather000': 'armor.leather_armor', 'shield0000': 'armor.shield'};
    test('mai detto: la CA più alta come prima; detto: solo ciò che è segnato', () {
      final c = _hero('CLS005', scores: {Ast.dex: 14, Ast.str: 15}, items: gear);
      expect(_ac(c), 18); // cotta di maglia 16 + scudo 2
      final leather = _wear(c, 'leather000');
      expect(_ac(leather), 15); // cuoio 11 + 2 + scudo 2: lo scudo non è mai stato detto
      final chain = _wear(leather, 'chain00000');
      expect(chain.play.items['leather000']!.worn, isFalse, reason: 'una sola armatura');
      expect(_ac(_wear(chain, 'chain00000', false)), 14); // 10 + 2 + scudo
      expect(_ac(_wear(_wear(chain, 'chain00000', false), 'shield0000', false)), 12);
    });

    test('senza addestramento: l\'armatura vale, lo scudo no', () {
      final c = _hero('CLS007', scores: {Ast.dex: 14}, items: gear);
      expect(_ac(c), 12);
      expect(_ac(_wear(c, 'chain00000')), 16);
      expect(_ac(_wear(c, 'shield0000')), 12);
    });

    test('si salva, si rilegge; nello zaino non è più indossata; indossarla la tira fuori', () {
      var c = _wear(_hero('CLS005', items: {...gear, 'bag0000000': 'item.backpack'}), 'chain00000');
      expect(decodeCharacter('a', encodeCharacter(c)).play.items['chain00000']!.worn, isTrue);
      expect(decodeCharacter('a', encodeCharacter(c)).play.items['shield0000']!.worn, isNull);
      c = moveItem(c, 'chain00000', 'bag0000000', (id) => _srd.byId[id]);
      expect(c.play.items['chain00000']!.worn, isFalse);
      c = _wear(c, 'chain00000');
      expect(c.play.items['chain00000']!.containerId, isNull);
      expect(() => _wear(c, 'bag0000000'), throwsStateError);
    });
  });

  group('attacchi', () {
    test('arma accurata, competenza, versatile e scudo, pesante, talento Tiro', () {
      final c = _hero('CLS005', level: 5, scores: {Ast.dex: 16, Ast.str: 12}, feats: const [FeatPick('TLN075')], items: {
        'dagger0000': 'weapon.dagger', 'long000000': 'weapon.longsword', 'great00000': 'weapon.greatsword', 'bow0000000': 'weapon.longbow', 'shield0000': 'armor.shield',
      });
      expect((_attack(c, 'dagger0000').hit!.value, '${_attack(c, 'dagger0000').damage}'), (6, '1d4 + 3'));
      expect((_attack(c, 'long000000').hit!.value, '${_attack(c, 'long000000').damage}', _attack(c, 'long000000').twoHands), (4, '1d8 + 1', null));
      expect('${_attack(_wear(c, 'shield0000', false), 'long000000').twoHands}', '1d10 + 1');
      expect(_attack(c, 'great00000').trouble, {AttackTrouble.heavyWeapon});
      expect(_attack(c, 'bow0000000').hit!.value, 8);
      expect(_attack(c, 'bow0000000').trouble, isEmpty);
      expect((_attack(c, 'unarmed').hit!.value, '${_attack(c, 'unarmed').damage}'), (4, '2'));
    });

    test('impugnate per prime, senza competenza, armatura senza addestramento', () {
      var c = _wear(_hero('CLS007', scores: {Ast.str: 14}, items: {'dagger0000': 'weapon.dagger', 'great00000': 'weapon.greatsword', 'chain00000': 'armor.chain_mail'}), 'great00000');
      expect(sheetAttacks(c, _srd, _actions).first.id, 'great00000');
      expect(_attack(c, 'great00000').hit!.value, 2);
      c = _wear(c, 'chain00000');
      expect(_attack(c, 'dagger0000').trouble, {AttackTrouble.untrainedArmor});
    });

    test('trucchetti al livello giusto: due raggi, dadi doppi, CD', () {
      final c = _hero('CLS012', level: 5, scores: {Ast.cha: 18}, spells: const SpellPicks(cantrips: ['CAN006', 'CAN003', 'CAN022']));
      final blast = _attack(c, 'CAN006');
      expect((blast.hit!.value, blast.times, '${blast.damage}'), (7, 2, '1d10'));
      expect('${_attack(c, 'CAN022').damage}', '2d8');
      expect((_attack(c, 'CAN003').hit, _attack(c, 'CAN003').dc!.value, _attack(c, 'CAN003').save), (null, 15, Ast.byCode('AST005')));
    });

    test('Monaco: dado di Arti marziali senza armatura, non con lo scudo', () {
      final c = _hero('CLS008', level: 5, scores: {Ast.dex: 16}, items: {'staff00000': 'weapon.quarterstaff', 'shield0000': 'armor.shield'});
      expect('${_attack(c, 'unarmed').damage}', '1d8 + 3');
      expect('${_attack(c, 'staff00000').damage}', '1d8 + 3');
      expect('${_attack(_wear(c, 'shield0000'), 'unarmed').damage}', '1');
    });
  });

  group('preparati', () {
    test('quando, quanti e fra quali per ogni classe che lancia', () {
      final when = {for (final id in ['CLS002', 'CLS003', 'CLS004', 'CLS007', 'CLS009', 'CLS010', 'CLS011', 'CLS012']) id: prepareView(_hero(id, level: 5).base, _srd)!};
      expect({for (final e in when.entries) e.key: e.value.when}, {
        'CLS002': PrepareWhen.levelUp, 'CLS003': PrepareWhen.restAny, 'CLS004': PrepareWhen.restAny, 'CLS007': PrepareWhen.restAny,
        'CLS009': PrepareWhen.restOne, 'CLS010': PrepareWhen.restOne, 'CLS011': PrepareWhen.levelUp, 'CLS012': PrepareWhen.levelUp,
      });
      expect(when['CLS003']!.max, 9);
      expect(when['CLS007']!.options, isEmpty, reason: 'solo dal libro');
      expect(when['CLS003']!.options.map(CreationCatalog.spellLevel).toSet(), {1, 2, 3});
      expect(prepareView(_hero('CLS005').base, _srd), isNull);
    });

    test('cambiare: il libro resta, una voce non visibile resta', () {
      final c = _hero('CLS007', spells: const SpellPicks(prepared: ['SPL041', 'SPL900'], book: ['SPL041', 'SPL037']));
      final v = prepareView(c.base, _srd)!;
      expect(v.options.map((e) => e.id), unorderedEquals(['SPL041', 'SPL037']));
      final s = prepareSpells(c, v, {'SPL037'}).base.build.spells;
      expect(s.prepared, ['SPL900', 'SPL037']);
      expect(s.book, ['SPL041', 'SPL037']);
    });
  });

  testWidgets('Battaglia: attacchi e Tira con i dadi veri, poi si torna a Esplora', (t) async {
    await pumpSheet(t, _hero('CLS005', scores: {Ast.str: 16}, items: {'great00000': 'weapon.greatsword'}), size: const Size(390, 3000));
    expect(_k('attacks'), findsNothing);
    await _tap(t, 'sheet-mode-battle');
    expect(find.text('+5 per colpire'), findsWidgets);
    expect(t.getSize(_k('attack-roll-great00000')).height, greaterThanOrEqualTo(48));
    await _tap(t, 'attack-roll-great00000');
    for (final n in ['12', '7']) {
      await t.enterText(find.byType(TextField).last, n);
      await t.pumpAndSettle();
      await t.tap(find.text('Conferma'));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pumpAndSettle();
    }
    expect(find.textContaining('Per colpire: 12 + 5 = 17'), findsOneWidget);
    expect(find.textContaining('7 (2d6) + 3'), findsOneWidget);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await _tap(t, 'sheet-mode-explore');
    expect(_k('attacks'), findsNothing);
  });

  testWidgets('dalla Borsa si indossa: riga segnata e salvata', (t) async {
    await pumpSheet(t, _hero('CLS007', items: {'chain00000': 'armor.chain_mail'}), size: const Size(390, 3000), tab: 'borsa');
    await _tap(t, 'inventory-row-chain00000');
    expect(find.textContaining('Non hai l\'addestramento'), findsOneWidget);
    await _tap(t, 'item-wear');
    await t.tap(find.text('Chiudi'));
    await t.pumpAndSettle();
    expect(_k('inventory-worn-chain00000'), findsOneWidget);
  });

  testWidgets('cambiare i preparati: conta, avvisa oltre il massimo, salva e annulla', (t) async {
    final d = readyDraft('CLS003');
    await pumpSheet(t, savedFrom(d, _srd), size: const Size(390, 5000), tab: 'magia');
    await _tap(t, 'prepare-open');
    expect(find.text('4 di 4'), findsOneWidget);
    final other = prepareView(savedFrom(d, _srd).base, _srd)!.options.firstWhere((e) => !d.prepared.contains(e.id)).id;
    await _tap(t, 'prepare-$other');
    expect(_k('prepare-over'), findsOneWidget);
    await _tap(t, 'prepare-${d.prepared.first}');
    expect(_k('prepare-over'), findsNothing);
    await _tap(t, 'prepare-save');
    expect(_k('done-undo'), findsOneWidget);
    await _tap(t, 'done-ok');
    expect(_k('sheet-spell-$other'), findsOneWidget);
    expect(_k('sheet-spell-${d.prepared.first}'), findsNothing);
  });

  for (final (size, text) in [(const Size(320, 700), 1.0), (const Size(320, 700), 2.0), (const Size(390, 844), 2.0), (const Size(768, 1024), 1.0), (const Size(1440, 900), 1.0), (const Size(1100, 700), 2.0)]) {
    testWidgets('${size.width.toInt()} px, testo ${text.toInt()}: Battaglia e preparati senza errori', (t) async {
      await pumpSheet(t, savedFrom(readyDraft('CLS012'), _srd), size: size, text: text, theme: ThemeMode.light);
      await _tap(t, 'sheet-mode-battle');
      expect(t.takeException(), isNull);
      await openSheetTab(t, 'magia');
      await _tap(t, 'prepare-open');
      expect(t.takeException(), isNull);
    });
  }
}
