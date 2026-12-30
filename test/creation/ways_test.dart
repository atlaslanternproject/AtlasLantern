// CREAZIONE — le altre strade (30/12/2026): Pronti (filtri, numeri delle mosse, "Gioca subito
// così"), Casuale (blocca e rigenera, Riepilogo), Scheda veloce (stessa bozza e stesso
// salvataggio). Una bozza iniziata non si sostituisce mai senza chiedere. 320 px con testo al 200%.
import 'dart:convert';
import 'dart:math';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_ready_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_attacks.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:atlaslantern_flutter/features/creation/presentation/ways/random_character_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../characters/page_harness.dart';
import 'creation_helpers.dart';
import 'ready_drafts.dart';

void main() {
  late CompendiumData data;
  late FakeCharacterRepository repo;
  setUpAll(() async => data = await loadCompendium());

  Future<void> open(WidgetTester t, String route, {CreationDraft? draft, Size size = const Size(412, 3000), double text = 1, bool light = false}) async {
    repo = FakeCharacterRepository();
    await pumpCreation(t, data, start: route, size: size, text: text, light: light, overrides: [
      characterRepositoryProvider.overrideWithValue(repo),
      currentUidProvider.overrideWithValue('u1'),
      readyCharactersProvider.overrideWith((ref) async => readyCharacters()),
      creationRandomProvider.overrideWithValue(Random(7)),
    ], prefs: {if (draft != null) creationDraftKey: jsonEncode(draftToJson(draft))});
    await t.pumpAndSettle();
  }

  CreationDraft now(WidgetTester t) =>
      ProviderScope.containerOf(t.element(find.byType(Scaffold).first)).read(creationDraftProvider);
  Future<void> tap(WidgetTester t, String key) async {
    await t.ensureVisible(find.byKey(Key(key)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(Key(key)));
    await t.pumpAndSettle();
  }

  test('numeri delle mosse: calcolati, con le Arti marziali del Monaco (REG148)', () {
    final catalog = CreationCatalog(data.byId.values);
    MoveNumbers? of(String cls, int move) {
      final c = readyCharacters().firstWhere((c) => c.id == cls);
      return moveNumbers(CreationView(c.draft, catalog), c.moves[move]);
    }

    final sword = of('CLS005', 0)!;
    expect((sword.hit, sword.dice, sword.modifier), (5, '2d6', 3));
    final bolt = of('CLS007', 1)!;
    expect((bolt.hit, bolt.dice, bolt.modifier), (5, '1d10', 0));
    final spear = of('CLS008', 0)!;
    expect((spear.hit, spear.dice, spear.modifier, spear.damage), (5, '1d6', 3, 'DMG008'));
    MoveNumbers? unarmed(String cls) => unarmedNumbers(CreationView(readyCharacters().firstWhere((c) => c.id == cls).draft, catalog));
    final strike = unarmed('CLS008')!;
    expect((strike.hit, strike.dice, strike.modifier, strike.damage), (5, '1d6', 3, 'DMG002'));
    expect([for (final c in readyCharacters()) if (unarmed(c.id) != null) c.id], ['CLS008']);
  });

  testWidgets('pronti: dodici, con i filtri', (t) async {
    await open(t, AppRoutes.creationReady);
    int shown() => readyCharacters().where((c) => find.byKey(Key('ready-${c.id}')).evaluate().isNotEmpty).length;
    expect(shown(), 12);
    await t.tap(find.text('Facili'));
    await t.pumpAndSettle();
    expect(shown(), readyCharacters().where((c) => c.difficulty.name == 'easy').length);
    await tap(t, 'ready-CLS005');
    expect(find.byKey(const Key('ready-play')), findsOneWidget);
    expect(find.textContaining('+5 per colpire'), findsOneWidget);
  });

  testWidgets('"Gioca subito così" chiede il nome e salva una copia', (t) async {
    await open(t, AppRoutes.creationReadyOne('CLS005'));
    await tap(t, 'ready-play');
    await tap(t, 'creation-name-ok');
    expect(repo.docs, isEmpty, reason: 'senza nome non si salva');
    await t.enterText(find.byKey(const Key('creation-name-field')), 'Bruna');
    await t.tap(find.byKey(const Key('creation-name-ok')));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect((repo.docs.values.single['base']! as Map)['name'], 'Bruna');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('una bozza iniziata non si sostituisce senza chiedere', (t) async {
    await open(t, AppRoutes.creationReadyOne('CLS005'), draft: readyDraft('CLS007', name: 'Elia'));
    await tap(t, 'ready-all');
    await t.tap(find.text('Annulla'));
    await t.pumpAndSettle();
    expect(now(t).name, 'Elia');
    await tap(t, 'ready-all');
    await t.tap(find.text('Sostituisci'));
    await t.pumpAndSettle();
    expect((now(t).classId, now(t).name, now(t).step), ('CLS005', '', 0));
  });

  testWidgets('casuale: ciò che è bloccato resta, poi si va al Riepilogo', (t) async {
    await open(t, AppRoutes.creationRandom);
    await tap(t, 'random-roll');
    String value(String l) => t.widget<Text>(find.byKey(Key('random-value-$l'))).data!;
    final cls = value('classe'), species = value('specie');
    await tap(t, 'random-lock-classe');
    var changed = false;
    for (var i = 0; i < 8; i++) {
      await tap(t, 'random-again');
      expect(value('classe'), cls);
      changed |= value('specie') != species;
    }
    expect(changed, isTrue);
    await tap(t, 'random-keep');
    expect(now(t).step, 9);
    expect(now(t).name, isEmpty);
    expect(find.byKey(const Key('creation-list')), findsOneWidget);
  });

  testWidgets('casuale: "Una parte la scelgo io" tiene la classe fissata', (t) async {
    await open(t, AppRoutes.creationRandom);
    await tap(t, 'random-mode-choose');
    await tap(t, 'random-fix-class');
    await t.tap(find.text('Druido').last);
    await t.pumpAndSettle();
    await tap(t, 'random-roll');
    expect(t.widget<Text>(find.byKey(const Key('random-value-classe'))).data, 'Druido');
  });

  testWidgets('scheda veloce: stessa bozza, stesse scelte, Conferma accesa solo se completa', (t) async {
    await open(t, AppRoutes.creationQuick, draft: readyDraft('CLS007', name: 'Elia'));
    expect(find.byKey(const Key('quick-classe-0')), findsOneWidget);
    expect(find.byKey(const Key('quick-dettagli-0')), findsOneWidget);
    await t.tap(find.text('Conferma'));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect((repo.docs.values.single['base']! as Map)['name'], 'Elia');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });

  testWidgets('scheda veloce vuota: non si salva niente', (t) async {
    await open(t, AppRoutes.creationQuick);
    await t.ensureVisible(find.text('Conferma'));
    await t.tap(find.text('Conferma'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(repo.docs, isEmpty);
  });

  for (final light in [false, true]) {
    testWidgets('320 px, testo al 200%, ${light ? 'chiaro' : 'scuro'}: niente esce dai bordi', (t) async {
      for (final r in [AppRoutes.creation, AppRoutes.creationQuick, AppRoutes.creationReady, AppRoutes.creationReadyOne('CLS002'), AppRoutes.creationRandom]) {
        await open(t, r, size: const Size(320, 700), text: 2, light: light, draft: readyDraft('CLS002'));
        final e = t.takeException();
        if (e is FlutterError) debugPrint(e.toStringDeep());
        expect(e, isNull, reason: r);
      }
      await tap(t, 'random-roll');
      expect(t.takeException(), isNull);
    });
  }
}
