// F5.5b — "Oggetto personale": nome, peso, quantità; solo nel personaggio (mai nel
// catalogo), pesa nel carico, si salva e si rilegge, controlli su nome e peso; nella scheda
// si aggiunge (peso in kg con la virgola), si vede la scritta "Oggetto personale", si modifica.
// Se fallisce: lib/features/characters/domain/personal_item.dart e
// presentation/inventory/personal_item_popup.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_changes.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_validation.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_item.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_weight.dart';
import 'package:atlaslantern_flutter/features/characters/domain/personal_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'character_helpers.dart';
import 'page_harness.dart';

void main() {
  test('si aggiunge, pesa nel carico, si rilegge uguale, mai nel catalogo', () {
    final c = addPersonalItem(hero(), const PersonalItem(name: ' Lettera di Mira ', weightLb: 0.5),
        quantity: 2, random: seeded());
    final row = c.play.items.values.single;
    expect(row.ref, personalItemRef);
    expect(row.personal!.name, 'Lettera di Mira');
    expect(catalog(personalItemRef), isNull);
    expect(totalLoadLb(c, catalog), 1.0);
    final back = decodeCharacter(c.id, encodeCharacter(c)).play.items.values.single;
    expect((back.personal!.name, back.personal!.weightLb, back.quantity), ('Lettera di Mira', 0.5, 2));
    expect(validateCharacter(c), isEmpty);
    expect(inventoryNotices(c, catalog), isEmpty); // non è un "oggetto mancante"
  });

  test('modifica: si salva solo il campo cambiato; nome vuoto o peso negativo rifiutati', () {
    final c = addPersonalItem(hero(), const PersonalItem(name: 'Anello', weightLb: 0), random: seeded());
    final id = c.play.items.keys.single;
    final after = editPersonalItem(c, id, const PersonalItem(name: 'Anello di nonna', weightLb: 0));
    expect(changedFields(c, after), {'play.items.$id.personal.name': 'Anello di nonna'});
    expect(() => addPersonalItem(c, const PersonalItem(name: '  ')), throwsStateError);
    expect(() => editPersonalItem(c, id, const PersonalItem(name: 'X', weightLb: -1)), throwsStateError);
    final broken = c.withItems({
      id: InventoryItem(entry: c.play.items[id]!.entry, personal: const PersonalItem(name: '')),
    });
    expect(validateCharacter(broken), contains(problemPersonal));
  });

  testWidgets('scheda: aggiungi con peso in kg, scritta "Oggetto personale", modifica', (t) async {
    final repo = FakeCharacterRepository()..seed(const Character(id: 'a', base: CharacterBase(name: 'Bram')));
    await pumpCharacterApp(t, repo, initial: '/characters/a', size: const Size(412, 3000)); // più alta: c'è il ritratto
    await openSheetTab(t, 'borsa');
    await t.tap(find.byKey(const Key('inventory-add')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('inventory-add-personal')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('personal-save')));
    await t.pumpAndSettle();
    expect(find.text('Scrivi un nome.'), findsOneWidget);
    await t.enterText(find.byKey(const Key('personal-name')), 'Diario');
    await t.enterText(find.byKey(const Key('personal-weight')), '0,5');
    await t.tap(find.byKey(const Key('personal-save')));
    await t.pumpAndSettle();
    var row = decodeCharacter('a', repo.docs['a']!).play.items.values.single;
    expect(row.personal!.weightLb, 1.0); // 0,5 kg = 1 lb (convenzione dei manuali italiani)
    expect(find.text('Oggetto personale'), findsOneWidget);
    expect(find.text('Diario'), findsOneWidget);
    await t.tap(find.text('Diario'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('item-open')), findsNothing); // mai nella Biblioteca
    await t.tap(find.byKey(const Key('item-edit-personal')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('personal-name')), 'Diario di viaggio');
    await t.tap(find.byKey(const Key('personal-save')));
    await t.pumpAndSettle();
    row = decodeCharacter('a', repo.docs['a']!).play.items.values.single;
    expect(row.personal!.name, 'Diario di viaggio');
  });
}
