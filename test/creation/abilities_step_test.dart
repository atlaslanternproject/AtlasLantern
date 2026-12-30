// CREAZIONE GUIDATA — passo 5 Caratteristiche (29/12/2026): solo serie standard (REG026), un
// valore già usato si scambia, punteggio con l'aumento del background (REG054, max 20) e il
// modificatore; stella sulle primarie della classe; nessuna scelta del metodo a schermo.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;

void main() {
  setUpAll(() async => _plain = await loadCompendium());

  test('scambio: un valore già usato passa all\'altra caratteristica', () {
    var s = assignStandardValue(const {}, 'AST001', 15);
    s = assignStandardValue(s, 'AST002', 14);
    s = assignStandardValue(s, 'AST002', 15);
    expect(s, {'AST002': 15, 'AST001': 14});
    s = assignStandardValue(s, 'AST003', 15);
    expect(s, {'AST003': 15, 'AST001': 14}, reason: 'chi non aveva un valore lo cede e resta vuoto chi lo aveva');
  });

  testWidgets('Mago + Sapiente (+2 INT, +1 COS): 15 + 2 = 17, stella su Intelligenza, Avanti a sei valori', (t) async {
    final full = {'AST001': 8, 'AST002': 13, 'AST003': 14, 'AST004': 15, 'AST005': 12, 'AST006': 10};
    await pumpCreation(t, _plain, prefs: {
      creationDraftKey: jsonEncode({
        'step': 4, 'classId': 'CLS007', 'backgroundId': 'BCK013', 'bgIncrease': {'AST004': 2, 'AST003': 1},
        'scores': {...full}..remove('AST006'),
      }),
    });
    expect(find.text('Tocca per assegnare'), findsOneWidget);
    expect(await nextAction(t), isNull);
    await t.drag(find.byKey(const Key('creation-list')), const Offset(0, 5000));
    await t.pumpAndSettle();
    expect(find.textContaining('In campagna il metodo per i punteggi lo sceglie il DM'), findsOneWidget);
    await tapKey(t, 'creation-ability-AST006');
    await tapKey(t, 'creation-value-10');
    expect(find.text('17'), findsOneWidget);
    expect(find.text('15 + 2 dal background'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('creation-ability-AST004')), matching: find.text('+3')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('creation-ability-AST004')), matching: find.byIcon(Icons.star)), findsOneWidget);
    expect(await nextAction(t), isNotNull);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ${light ? 'chiaro' : 'scuro'}', (t) async {
      await pumpCreation(t, _plain,
          prefs: {creationDraftKey: jsonEncode({'step': 4, 'classId': 'CLS005'})}, size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-ability-AST001');
      await tapKey(t, 'creation-value-15');
      expect(t.takeException(), isNull);
    });
  }
}
