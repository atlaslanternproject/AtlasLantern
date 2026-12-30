// CREAZIONE GUIDATA — passo 2 Background (29/12/2026):
// - i 4 background SRD dalla Biblioteca; quello privato finto solo per chi è nel gruppo;
// - aumenti come REG054: "+2 e +1" su due diverse o "+1, +1, +1"; Avanti solo se ammessi;
// - Soldato: lo strumento si sceglie fra quelli dei dati;
// - 320 px con testo al 200%, scuro e chiaro.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/presentation/creation_increase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;
late CompendiumData _member;
final _atBackground = {creationDraftKey: jsonEncode({'step': 1})};

void main() {
  setUpAll(() async {
    _plain = await loadCompendium();
    _member = await loadCompendium(member: true);
  });

  FilledButton next(WidgetTester t) => t.widget<FilledButton>(find.byKey(const Key('creation-next')));

  testWidgets('4 background SRD; quello privato solo per chi è nel gruppo', (t) async {
    await pumpCreation(t, _plain, prefs: _atBackground);
    for (final id in ['BCK001', 'BCK005', 'BCK013', 'BCK015']) {
      expect(find.byKey(Key('creation-background-$id')), findsOneWidget);
    }
    expect(find.byKey(const Key('creation-background-BCK900')), findsNothing);
    await pumpCreation(t, _member, prefs: _atBackground);
    expect(find.byKey(const Key('creation-background-BCK900')), findsOneWidget);
  });

  testWidgets('Criminale: +2 e +1 su due diverse, poi +1 a tutte e tre; adatto alla classe scelta', (t) async {
    await pumpCreation(t, _plain, prefs: {creationDraftKey: jsonEncode({'step': 1, 'classId': 'CLS007'})});
    await tapKey(t, 'creation-background-BCK005');
    expect(find.text("Adatto a un Mago: alza l'Intelligenza"), findsOneWidget);
    expect(next(t).onPressed, isNull);
    await tapKey(t, 'creation-increase-two');
    await tapKey(t, 'creation-plus-AST004');
    expect(next(t).onPressed, isNull, reason: 'manca il +1');
    await tapKey(t, 'creation-plus-AST003');
    expect(tapIncrease({'AST004': 2, 'AST003': 1}, 'AST002'), {'AST004': 2, 'AST002': 1}, reason: 'la terza prende il posto del +1');
    expect(tapIncrease({'AST004': 2, 'AST003': 1}, 'AST004'), {'AST003': 1}, reason: 'toccando di nuovo si toglie');
    expect(next(t).onPressed, isNotNull);
    await tapKey(t, 'creation-increase-three');
    expect(next(t).onPressed, isNotNull);
  });

  testWidgets('Soldato: lo strumento a scelta viene dai dati', (t) async {
    await pumpCreation(t, _plain, prefs: _atBackground);
    await tapKey(t, 'creation-background-BCK015');
    await tapKey(t, 'creation-increase-three');
    expect(next(t).onPressed, isNull, reason: 'manca lo strumento');
    await tapKey(t, 'creation-tool-TLS021');
    expect(next(t).onPressed, isNotNull);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ${light ? 'chiaro' : 'scuro'}', (t) async {
      await pumpCreation(t, _plain, prefs: _atBackground, size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-background-BCK015');
      await tapKey(t, 'creation-increase-two');
      await tapKey(t, 'creation-plus-AST001');
      expect(t.takeException(), isNull);
    });
  }
}
