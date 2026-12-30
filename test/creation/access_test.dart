// CREAZIONE — accessibilità e porta d'ingresso (30/12/2026): stile Warlock scuro e chiaro senza
// errori, aree da 48 px con un nome per il lettore di schermo, scelta con la sola tastiera; Lucien
// spiega "Come vuoi iniziare?" solo la prima volta; l'interruttore di FeatureFlags (qui acceso
// dalla prova) manda "Nuovo personaggio" alla creazione, spento apre il modulo breve.
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_open_provider.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_ready_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:atlaslantern_flutter/features/creation/presentation/creation_method_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:convert';
import '../characters/page_harness.dart';
import 'creation_helpers.dart';
import 'ready_drafts.dart';

const _routes = [AppRoutes.creation, AppRoutes.creationQuick, AppRoutes.creationReady, '${AppRoutes.creationReady}/CLS012', AppRoutes.creationRandom];

void main() {
  late CompendiumData data;
  setUpAll(() async => data = await loadCompendium());

  Future<void> open(WidgetTester t, String route, {int step = 0, bool light = false, String? style, Size size = const Size(412, 900)}) => pumpCreation(t, data,
      start: route,
      size: size,
      light: light,
      style: style,
      prefs: {creationDraftKey: jsonEncode(draftToJson(readyDraft('CLS012').withStep(step)))},
      overrides: [
        readyCharactersProvider.overrideWith((ref) async => readyCharacters()),
        characterRepositoryProvider.overrideWithValue(FakeCharacterRepository()),
        currentUidProvider.overrideWithValue('u1'),
      ]);

  for (final light in [false, true]) {
    testWidgets('stile Warlock ${light ? 'chiaro' : 'scuro'}: quattro strade e dieci passi, aree da 48 px con un nome', (t) async {
      final handle = t.ensureSemantics();
      for (final r in _routes) {
        await open(t, r, light: light, style: 'warlock');
        expect(t.takeException(), isNull, reason: r);
        await expectLater(t, meetsGuideline(androidTapTargetGuideline), reason: r);
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline), reason: r);
      }
      for (var s = 0; s < 10; s++) {
        await open(t, AppRoutes.creationGuided, step: s, light: light, style: 'warlock');
        expect(t.takeException(), isNull, reason: 'passo ${s + 1}');
        await expectLater(t, meetsGuideline(androidTapTargetGuideline), reason: 'passo ${s + 1}');
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline), reason: 'passo ${s + 1}');
      }
      handle.dispose();
    });
  }

  testWidgets('tastiera: Tab e Invio aprono un personaggio pronto', (t) async {
    await open(t, AppRoutes.creationReady);
    for (var i = 0; i < 30 && find.byKey(const Key('ready-play')).evaluate().isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null && focused.findAncestorWidgetOfExactType<InkWell>()?.key == const Key('ready-CLS001')) {
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
      }
    }
    expect(find.byKey(const Key('ready-play')), findsOneWidget);
  });

  testWidgets('Lucien spiega la pagina solo la prima volta', (t) async {
    final box = await pumpCharacterApp(t, FakeCharacterRepository(), home: const CreationMethodPage(), tips: true);
    expect(find.textContaining('dieci passi. Ogni scelta'), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-skip')));
    await t.pumpAndSettle();
    expect(find.textContaining('dieci passi. Ogni scelta'), findsNothing);
    expect(box.read(creationDraftProvider).isEmpty, isTrue);
  });

  for (final on in [true, false]) {
    testWidgets('interruttore ${on ? 'acceso: si apre "Crea personaggio"' : 'spento: modulo breve'}', (t) async {
      await pumpCharacterApp(t, FakeCharacterRepository(), overrides: [guidedCreationProvider.overrideWithValue(on)]);
      await t.tap(find.byKey(const Key('character-new')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('creation-method-guided')), on ? findsOneWidget : findsNothing);
      expect(find.byKey(const Key('character-name')), on ? findsNothing : findsOneWidget);
    });
  }
}
