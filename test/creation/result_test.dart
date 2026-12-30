// Dalla bozza al personaggio (30/12/2026): i quattro numeri con la somma spiegata, l'inventario di
// partenza e ciò che manca. Numeri fatti a mano sull'SRD 5.2.1.
// Se fallisce: creation_numbers.dart, creation_inventory.dart, creation_missing.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_missing.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_numbers.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_result.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../characters/character_helpers.dart' show seeded;
import 'creation_helpers.dart';
import 'ready_drafts.dart';

late CreationCatalog _c;
CreationView _v(CreationDraft d) => CreationView(d, _c);
Character _made(CreationDraft d) => characterFromDraft(_v(d), id: 'c1', lang: 'it', random: seeded());

void main() {
  setUpAll(() async => _c = CreationCatalog((await loadCompendium()).byId.values));

  test('Guerriero nano: PF 13, CA 17 (cotta di maglia 16 + Difesa 1), Iniziativa +1, 30 piedi', () {
    final n = creationNumbers(_v(readyDraft('CLS005')));
    expect((n.hp!.value, n.ac!.value, n.initiative!.value, n.speed!.value), (13, 17, 1, 30));
    for (final e in [n.hp!, n.ac!, n.initiative!, n.speed!]) {
      expect(e.steps.fold(0, (a, s) => a + s.value), e.value, reason: 'le righe spiegate danno il totale');
    }
  });

  test('difesa senza armatura: Barbaro DES 14 + COS 14 = 14, Monaco DES 17 + SAG 14 = 15', () {
    expect(creationNumbers(_v(readyDraft('CLS001'))).ac!.value, 14);
    expect(creationNumbers(_v(readyDraft('CLS008'))).ac!.value, 15);
  });

  test("Allerta: il bonus di competenza si somma all'iniziativa (Ladro DES 17: +3 +2)", () {
    expect(creationNumbers(_v(readyDraft('CLS006'))).initiative!.value, 5);
  });

  test('bozza vuota: nessun numero e nessun errore', () {
    final n = creationNumbers(_v(const CreationDraft()));
    expect([n.hp, n.ac, n.initiative, n.speed], everyElement(isNull));
  });

  test('inventario: contenuto della dotazione nello zaino, frecce nella faretra, monete sommate', () {
    final rogue = _made(readyDraft('CLS006')).play;
    final quiver = rogue.items.entries.where((e) => e.value.ref == _c.byId['OBJ058']!.data['storage']).firstOrNull;
    expect(quiver, isNotNull);
    expect(rogue.items.values.any((i) => i.ref == 'OBJ058' && i.containerId == quiver!.key), isTrue);
    expect(rogue.items.values.where((i) => i.containerId != null).length, greaterThan(3));

    final wizard = _made(readyDraft('CLS007')).play;
    final book = wizard.items.values.where((i) => i.personal?.name == 'Libro degli incantesimi').single;
    expect(book.personal!.weightLb, 3);
    expect(wizard.purse[Coin.gp], 5 + 8, reason: '5 mo del mago + 8 mo del background');
  });

  test('solo monete: niente oggetti, somma giusta', () {
    final d = readyDraft('CLS007').withClassEquipment('b').withBgEquipment('b');
    final play = _made(d).play;
    expect(play.items, isEmpty);
    expect(play.purse[Coin.gp], 55 + 50);
  });

  test('aumenti, scelte di classe e talenti al loro posto', () {
    final b = _made(readyDraft('CLS003')).base.build;
    expect(b.background!.increase, {'AST005': 2, 'AST006': 1});
    expect(b.classes.single.choices['divineOrder_1'], ['protector']);
    expect(b.feats.single.choices, {'spellList': ['cleric'], 'spellAbility': ['AST005'], 'cantrips': ['CAN014', 'CAN028'], 'spell': ['SPL040']});
  });

  test('cosa manca, detto con precisione', () {
    final full = readyDraft('CLS007');
    List<String> missing(CreationDraft d) => [for (final m in creationMissing(_v(d))) '${m.choice?.id ?? m.what} ${m.have}/${m.need}'];
    expect(missing(full.withName('  ')), ['name 0/1']);
    // Un incantesimo in meno nel libro: basta quell'avviso, non anche quello dei preparati.
    expect(missing(full.withPicks('book', full.book.take(5).toList())), ['book 5/6']);
    expect(missing(full.withScores(const {})), ['scores 0/1']);
    expect(missing(full.withClassEquipment(null)), ['equipment 0/1']);
    expect(missing(const CreationDraft()).take(3), ['entry 0/1', 'entry 0/1', 'entry 0/1']);
  });
}
