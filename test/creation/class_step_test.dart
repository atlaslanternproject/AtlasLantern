// CREAZIONE GUIDATA — passo 1 Classe e cornice dei passi (29/12/2026):
// - le classi vengono dal compendio visibile: la classe privata finta compare solo per chi è
//   nel gruppo; senza testo italiano mostra "Testo in arrivo"; senza dati si vede ma non si sceglie;
// - il riquadro mostra le sottoclassi con il livello e le abilità da scegliere (quante dai dati);
// - "Avanti" si accende solo a passo completo; la bozza resta sul dispositivo;
// - telefono da 320 px con testo al 200% e computer, tema scuro e chiaro: niente fuori schermo.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;
late CompendiumData _member;

void main() {
  setUpAll(() async {
    _plain = await loadCompendium();
    _member = await loadCompendium(member: true);
  });

  testWidgets('le 12 classi SRD; la classe privata solo per chi è nel gruppo', (t) async {
    await pumpCreation(t, _plain);
    for (final id in ['CLS001', 'CLS007', 'CLS012']) {
      expect(find.byKey(Key('creation-class-$id')), findsOneWidget);
    }
    expect(find.byKey(const Key('creation-class-CLS900')), findsNothing);
    await pumpCreation(t, _member);
    expect(find.byKey(const Key('creation-class-CLS900')), findsOneWidget);
  });

  testWidgets('Mago: dati, sottoclassi con il livello, due abilità; poi Avanti', (t) async {
    await pumpCreation(t, _plain);
    final next = find.byKey(const Key('creation-next'));
    expect(t.widget<FilledButton>(next).onPressed, isNull);
    await tapKey(t, 'creation-class-CLS007');
    expect(find.text('Dado Vita d6'), findsOneWidget);
    expect(find.text('Sottoclassi (si sceglie al 3° livello)'), findsOneWidget);
    expect(find.byKey(const Key('creation-subclass-SCL007')), findsNothing, reason: 'sul telefono la riga parte chiusa');
    await tapKey(t, 'creation-fold-subclasses');
    expect(find.byKey(const Key('creation-subclass-SCL007')), findsOneWidget);
    expect(find.text('0 di 2'), findsOneWidget);
    await tapKey(t, 'creation-skill-ABL003');
    await tapKey(t, 'creation-skill-ABL010');
    await tapKey(t, 'creation-skill-ABL011'); // la terza non entra
    expect(find.text('2 di 2'), findsOneWidget);
    expect(t.widget<FilledButton>(next).onPressed, isNotNull);
    final saved = (await SharedPreferences.getInstance()).getString(creationDraftKey)!;
    expect(jsonDecode(saved), containsPair('classId', 'CLS007'));
    expect((jsonDecode(saved) as Map)['classSkills'], ['ABL003', 'ABL010']);
  });

  testWidgets('bozza ritrovata riaprendo; voce privata: "Testo in arrivo", voce senza dati non si sceglie', (t) async {
    await pumpCreation(t, _member, prefs: {creationDraftKey: jsonEncode({'classId': 'CLS900'})});
    expect(find.byKey(const Key('creation-detail-CLS900')), findsOneWidget);
    expect(find.text('Testo in arrivo'), findsOneWidget);
    await tapKey(t, 'creation-fold-subclasses');
    expect(find.byKey(const Key('creation-subclass-SCL900')), findsOneWidget, reason: 'sottoclasse privata della classe privata');
    await tapKey(t, 'creation-class-CLS901');
    expect(find.byKey(const Key('creation-detail-CLS901')), findsNothing, reason: 'non si sceglie');
    expect(find.byKey(const Key('creation-detail-CLS900')), findsOneWidget);
  });

  testWidgets('"Scopri di più" apre la carta della Biblioteca', (t) async {
    await pumpCreation(t, _plain);
    await tapKey(t, 'creation-class-CLS012');
    await tapKey(t, 'creation-more');
    expect(find.byKey(const Key('class-tab-table')), findsOneWidget);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200% e computer, ${light ? 'chiaro' : 'scuro'}: niente fuori schermo', (t) async {
      await pumpCreation(t, _plain, size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-class-CLS003');
      await t.drag(find.byKey(const Key('creation-list')), const Offset(0, 5000));
      await t.pumpAndSettle();
      await tapKey(t, 'creation-step-10');
      expect(find.byKey(const Key('creation-summary-classe')), findsOneWidget, reason: 'il Riepilogo si apre');
      expect(t.takeException(), isNull);
      await pumpCreation(t, _plain, size: const Size(1440, 1000), light: light);
      await tapKey(t, 'creation-class-CLS003');
      expect(t.getTopLeft(find.byKey(const Key('creation-detail-CLS003'))).dx,
          greaterThan(t.getTopLeft(find.byKey(const Key('creation-class-CLS003'))).dx), reason: 'riquadro a destra');
      expect(t.takeException(), isNull);
    });
  }
}
