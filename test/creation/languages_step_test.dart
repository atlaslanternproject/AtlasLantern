// CREAZIONE GUIDATA — passo 4 Lingue (REG068, 29/12/2026): Comune sempre segnato, due lingue
// standard dalle voci visibili (le rare non ci sono), la terza non entra; Avanti a 2 di 2;
// 320 px con testo al 200%, scuro e chiaro.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;
final _atLanguages = {creationDraftKey: jsonEncode({'step': 3})};

void main() {
  setUpAll(() async => _plain = await loadCompendium());

  testWidgets('Comune sempre, due standard, niente rare', (t) async {
    await pumpCreation(t, _plain, prefs: _atLanguages);
    final next = find.byKey(const Key('creation-next'));
    expect(find.text('Comune (sempre)'), findsOneWidget);
    expect(find.byKey(const Key('creation-language-LNG016')), findsNothing, reason: 'Infernale è rara');
    await tapKey(t, 'creation-language-LNG003');
    expect(t.widget<FilledButton>(next).onPressed, isNull);
    await tapKey(t, 'creation-language-LNG009');
    await tapKey(t, 'creation-language-LNG002'); // la terza non entra
    expect(find.text('2 di 2'), findsOneWidget);
    expect(t.widget<FilledButton>(next).onPressed, isNotNull);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ${light ? 'chiaro' : 'scuro'}', (t) async {
      await pumpCreation(t, _plain, prefs: _atLanguages, size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-language-LNG008');
      expect(t.takeException(), isNull);
    });
  }
}
