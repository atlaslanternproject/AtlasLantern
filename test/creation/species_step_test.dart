// CREAZIONE GUIDATA — passo 3 Specie (29/12/2026):
// - le 9 specie SRD; quella privata finta solo per chi è nel gruppo;
// - Elfo: lignaggio, caratteristica per gli incantesimi e abilità di Sensi acuti (dai dati);
// - Umano: taglia a scelta e un'abilità qualsiasi; Avanti solo a scelte complete;
// - 320 px con testo al 200%, scuro e chiaro.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;
late CompendiumData _member;
final _atSpecies = {creationDraftKey: jsonEncode({'step': 2})};

void main() {
  setUpAll(() async {
    _plain = await loadCompendium();
    _member = await loadCompendium(member: true);
  });

  FilledButton next(WidgetTester t) => t.widget<FilledButton>(find.byKey(const Key('creation-next')));

  testWidgets('9 specie SRD; quella privata solo per chi è nel gruppo', (t) async {
    await pumpCreation(t, _plain, prefs: _atSpecies);
    expect(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('creation-species-SPC')),
        findsNWidgets(9));
    await pumpCreation(t, _member, prefs: _atSpecies);
    expect(find.byKey(const Key('creation-species-SPC900')), findsOneWidget);
  });

  testWidgets('Elfo: lignaggio, caratteristica degli incantesimi, abilità di Sensi acuti', (t) async {
    await pumpCreation(t, _plain, prefs: _atSpecies);
    await tapKey(t, 'creation-species-SPC003');
    expect(find.byKey(const Key('creation-size-medium')), findsNothing, reason: 'taglia fissa');
    await tapKey(t, 'creation-option-highElf');
    await tapKey(t, 'creation-spell-ability-AST004');
    expect(next(t).onPressed, isNull);
    expect(find.byKey(const Key('creation-species-skill-ABL003')), findsNothing, reason: 'solo le tre di Sensi acuti');
    await tapKey(t, 'creation-species-skill-ABL013');
    expect(next(t).onPressed, isNotNull);
  });

  testWidgets('Umano: taglia, un\'abilità qualsiasi e il talento Origini con le sue scelte', (t) async {
    await pumpCreation(t, _plain, prefs: _atSpecies);
    await tapKey(t, 'creation-species-SPC010');
    await tapKey(t, 'creation-size-small');
    expect(await nextAction(t), isNull);
    await tapKey(t, 'creation-species-skill-ABL003');
    expect(await nextAction(t), isNull, reason: 'manca il talento');
    await tapKey(t, 'creation-fold-species.feat');
    await tapKey(t, 'creation-pick-species.feat-TLN005');
    expect(await nextAction(t), isNotNull, reason: 'Allerta non chiede altro');
    await tapKey(t, 'creation-pick-species.feat-TLN001');
    expect(await nextAction(t), isNull, reason: 'Abile: tre abilità o strumenti');
    await tapKey(t, 'creation-fold-speciesFeat.proficiencies');
    await tapKey(t, 'creation-pick-speciesFeat.proficiencies-ABL003');
    expect(find.text('0 di 3'), findsWidgets, reason: 'Arcano l\'ha già dalla specie');
    for (final x in ['ABL004', 'ABL005', 'TLS019']) {
      await tapKey(t, 'creation-pick-speciesFeat.proficiencies-$x');
    }
    expect(await nextAction(t), isNotNull);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ${light ? 'chiaro' : 'scuro'}', (t) async {
      await pumpCreation(t, _plain, prefs: _atSpecies, size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-species-SPC009');
      expect(t.takeException(), isNull);
    });
  }
}
