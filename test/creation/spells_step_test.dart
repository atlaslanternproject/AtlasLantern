// CREAZIONE GUIDATA — passo 7 Incantesimi (29/12/2026): conti del 1° livello (REG067), libro del
// Mago (REG069) con i preparati presi dal libro, lista della classe da data.classes, incantesimo
// privato solo per chi è nel gruppo, avviso quando le voci non bastano.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_spells.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';

late CompendiumData _plain;
late CompendiumData _member;

Map<String, Object> _draft(Map<String, Object?> d) => {creationDraftKey: jsonEncode({'step': 6, ...d})};
const _book = ['SPL001', 'SPL005', 'SPL009', 'SPL010', 'SPL011', 'SPL013'];

void main() {
  setUpAll(() async {
    _plain = await loadCompendium();
    _member = await loadCompendium(member: true);
  });

  test('conti del 1° livello dalla tabella della classe', () {
    CreationView of(String id) => CreationView(CreationDraft(classId: id), CreationCatalog(_plain.byId.values));
    final wizard = of('CLS007');
    expect([for (final c in ['cantrips', 'prepared', 'book']) wizard.choice(c)?.count], [3, 4, 6]);
    expect(wizard.choice('cantrips')!.from.every((id) => id.startsWith('CAN')), isTrue);
    final paladin = of('CLS009');
    expect([for (final c in ['cantrips', 'prepared', 'book']) paladin.choice(c)?.count], [null, 2, null]);
    expect(toggleSpell(const ['A', 'B'], 'C', 2), ['A', 'B']);
    expect(toggleSpell(const ['A', 'B'], 'A', 2), ['B']);
  });

  testWidgets('Mago: 3 trucchetti, libro di 6, 4 preparati dal libro; togliere dal libro toglie il preparato', (t) async {
    await pumpCreation(t, _plain, prefs: _draft({'classId': 'CLS007'}));
    // Sul telefono si parte da sei voci: "Mostra tutti" apre l'elenco intero.
    expect(find.text('Tocco gelido'), findsNothing);
    await tapKey(t, 'creation-cantrip-all');
    expect(find.text('Tocco gelido'), findsOneWidget);
    await tapKey(t, 'creation-book-all');
    expect(find.byKey(const Key('creation-book-SPL900')), findsNothing, reason: 'incantesimo privato: solo nel gruppo');
    for (final c in ['CAN004', 'CAN005', 'CAN007']) {
      await tapKey(t, 'creation-cantrip-$c');
    }
    expect(find.byKey(const Key('creation-detail-CAN007')), findsOneWidget);
    for (final s in _book) {
      await tapKey(t, 'creation-book-$s');
    }
    expect(await nextAction(t), isNull);
    for (final s in _book.take(4)) {
      await tapKey(t, 'creation-prepared-$s');
    }
    expect(await nextAction(t), isNotNull);
    await tapKey(t, 'creation-book-SPL001');
    expect(find.byKey(const Key('creation-prepared-SPL001')), findsNothing);
    expect(await nextAction(t), isNull);
  });

  testWidgets('Guerriero: niente incantesimi, passo già completo', (t) async {
    await pumpCreation(t, _plain, prefs: _draft({'classId': 'CLS005'}));
    expect(find.text('La tua classe non lancia incantesimi al 1º livello: puoi andare avanti.'), findsOneWidget);
    expect(await nextAction(t), isNotNull);
  });

  testWidgets('nel gruppo: l\'incantesimo privato nel libro del Mago; la classe privata avvisa che le voci non bastano', (t) async {
    await pumpCreation(t, _member, prefs: _draft({'classId': 'CLS007'}));
    await tapKey(t, 'creation-book-all');
    expect(find.byKey(const Key('creation-book-SPL900')), findsOneWidget);
    // Il libro (REG069) vale solo per la lista del Mago: la classe privata ha i preparati diretti.
    await pumpCreation(t, _member, prefs: _draft({'classId': 'CLS900'}));
    expect(find.byKey(const Key('creation-book-SPL900')), findsOneWidget);
    expect(find.byKey(const Key('creation-cantrip-short')), findsOneWidget);
    expect(find.byKey(const Key('creation-book-short')), findsOneWidget);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ${light ? 'chiaro' : 'scuro'}', (t) async {
      await pumpCreation(t, _plain,
          prefs: _draft({'classId': 'CLS003'}), size: const Size(320, 900), text: 2, light: light);
      await tapKey(t, 'creation-cantrip-CAN008');
      await tapKey(t, 'creation-prepared-SPL003');
      expect(t.takeException(), isNull);
    });
  }
}
