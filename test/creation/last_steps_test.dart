// Passi 8, 9 e 10 (30/12/2026): Aspetto, Dettagli e Riepilogo con Conferma.
// Se fallisce: steps/appearance_step.dart, details_step.dart, summary_step.dart, creation_frame.dart.
import 'dart:convert';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_story.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_draft_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft_codec.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'creation_helpers.dart';
import 'ready_drafts.dart';

late CompendiumData _data;
Map<String, Object> _prefs(CreationDraft d, int step) => {creationDraftKey: jsonEncode(draftToJson(d.withStep(step)))};
CreationDraft _draft(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byKey(const Key('creation-list')))).read(creationDraftProvider);
Finder _field(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));
FilledButton _next(WidgetTester t) => t.widget(find.byKey(const Key('creation-next')));

void main() {
  setUpAll(() async => _data = await loadCompendium());

  testWidgets('Aspetto: si scrive nelle cornici, il conto compare solo vicino al limite', (t) async {
    await pumpCreation(t, _data, prefs: _prefs(readyDraft('CLS007', name: ''), 7));
    expect(find.text('Senza nome'), findsOneWidget);
    expect(find.text('Elfo, Mago 1, Sapiente'), findsOneWidget);
    await t.enterText(_field('creation-story-age'), '24 anni');
    await t.pump(const Duration(seconds: 1));
    expect(_draft(t).story['age'], '24 anni');
    expect(find.textContaining('caratteri'), findsNothing);
    await t.enterText(_field('creation-story-age'), 'a' * 38);
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Restano 2 caratteri'), findsOneWidget);
    await t.enterText(_field('creation-story-age'), 'b' * 60);
    await t.pump(const Duration(seconds: 1));
    expect(_draft(t).story['age'], 'b' * storyLimits['age']!, reason: 'oltre il limite non si scrive');
    expect(find.text('Hai raggiunto il limite'), findsOneWidget);
  });

  testWidgets('Aspetto: ritratto e sprite dicono "in arrivo"', (t) async {
    await pumpCreation(t, _data, prefs: _prefs(readyDraft('CLS007'), 7));
    await tapKey(t, 'creation-sprite');
    expect(find.text('Ho capito'), findsOneWidget);
  });

  testWidgets('Dettagli: nome fermo a 40, nove allineamenti e nessuno già scelto', (t) async {
    await pumpCreation(t, _data, prefs: _prefs(readyDraft('CLS007', name: ''), 8));
    await t.enterText(_field('creation-name'), 'E' * 50);
    await t.pump(const Duration(seconds: 1));
    expect(_draft(t).name.length, 40);
    await tapKey(t, 'creation-fold-alignment');
    expect(_draft(t).story[storyAlignment], isNull);
    for (final c in alignmentCodes) {
      expect(find.byKey(Key('creation-alignment-$c')), findsOneWidget);
    }
    await tapKey(t, 'creation-alignment-NG');
    expect(_draft(t).story[storyAlignment], 'NG');
    await tapKey(t, 'creation-alignment-NG');
    expect(_draft(t).story[storyAlignment], isNull, reason: 'un secondo tocco lo toglie');
  });

  testWidgets('Dettagli: con la tastiera aperta il campo resta visibile', (t) async {
    await pumpCreation(t, _data, size: const Size(390, 800), prefs: _prefs(readyDraft('CLS007'), 8));
    await t.dragUntilVisible(find.byKey(const Key('creation-story-backstory')), find.byKey(const Key('creation-list')), const Offset(0, -200));
    await t.pumpAndSettle();
    await t.showKeyboard(_field('creation-story-backstory'));
    t.view.viewInsets = const FakeViewPadding(bottom: 350);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    await t.enterText(_field('creation-story-backstory'), 'parole');
    await t.pumpAndSettle();
    expect(t.getRect(_field('creation-story-backstory')).top, lessThan(450));
  });

  testWidgets('Riepilogo: tutto a posto = Conferma accesa; "Perché questo numero?" spiega la CA', (t) async {
    await pumpCreation(t, _data, prefs: _prefs(readyDraft('CLS005', name: 'Elia'), 9));
    expect(_next(t).onPressed, isNotNull);
    expect(find.text('Conferma'), findsOneWidget);
    expect(find.text('Elia'), findsOneWidget);
    await tapKey(t, 'creation-number-ac');
    expect(find.text('Perché questo numero?'), findsOneWidget);
    expect(find.text('Classe Armatura, nel tuo caso: 17'), findsOneWidget);
    expect(find.text('Cotta di maglia'), findsOneWidget);
  });

  testWidgets('Riepilogo: manca un incantesimo, "Vai" apre il passo e Conferma è spenta', (t) async {
    final d = readyDraft('CLS007');
    await pumpCreation(t, _data, prefs: _prefs(d.withPicks('book', d.book.take(5).toList()), 9));
    expect(find.text('Manca un incantesimo nel libro'), findsOneWidget);
    expect(find.text('Ne hai scelti 5 su 6'), findsOneWidget);
    expect(_next(t).onPressed, isNull);
    await t.tap(find.text('Vai').first);
    await t.pumpAndSettle();
    expect(_draft(t).step, 6);
  });

  testWidgets('Riepilogo: senza nome lo dice, e la riga porta a Dettagli', (t) async {
    await pumpCreation(t, _data, prefs: _prefs(readyDraft('CLS007', name: ' '), 9));
    expect(find.text('Manca il nome del personaggio'), findsOneWidget);
    await tapKey(t, 'creation-summary-dettagli');
    expect(_draft(t).step, 8);
  });

  for (final step in [7, 8, 9]) {
    for (final light in [false, true]) {
      testWidgets('passo ${step + 1}, 320 px con testo al 200% e computer, ${light ? 'chiaro' : 'scuro'}: niente fuori schermo', (t) async {
        for (final (size, text) in [(const Size(320, 900), 2.0), (const Size(1440, 1000), 1.0)]) {
          await pumpCreation(t, _data, size: size, text: text, light: light, prefs: _prefs(readyDraft('CLS004'), step));
          await t.drag(find.byKey(const Key('creation-list')), const Offset(0, -4000));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '$size');
        }
      });
    }
  }
}
