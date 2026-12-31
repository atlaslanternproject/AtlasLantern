// SCHEDA — "Tira" dentro "Perché questo numero?" (31/12/2026): tiro salvezza con i dadi veri, bonus
// giusto, Avvelenato che dà svantaggio alle prove ma non ai tiri salvezza, PF senza "Tira".
// E la Taverna: con lo stato di gioco spento solo i PF massimi, con quello acceso gli attuali.
// Se fallisce: overview/check_roll.dart, sheet_why.dart, presentation/tavern/.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_skills.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/characters_page.dart';
import 'package:atlaslantern_flutter/features/characters/providers/game_state_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import '../../creation/creation_helpers.dart' show loadCompendium;
import '../page_harness.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;
Finder _k(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(_k(key));
  await t.pumpAndSettle();
  await t.tap(_k(key));
  await t.pumpAndSettle();
}

Future<void> _die(WidgetTester t, int n) async {
  await t.enterText(find.byType(TextField).last, '$n');
  await t.pumpAndSettle();
  await t.tap(find.text('Conferma'));
  for (var i = 0; i < 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pumpAndSettle();
  }
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  testWidgets('tiro salvezza: "Tira" somma il bonus spiegato; i PF non si tirano', (t) async {
    final c = savedFrom(readyDraft('CLS005'), _srd);
    final save = sheetSkills(c.base, _srd).saves.firstWhere((s) => s.of == Ast.str).bonus.value;
    await pumpSheet(t, c, size: const Size(390, 3000));
    await _tap(t, 'sheet-number-hp');
    expect(_k('why-roll'), findsNothing);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await _tap(t, 'sheet-all-checks');
    await _tap(t, 'sheet-save-AST001');
    await _tap(t, 'why-roll');
    await _die(t, 11);
    expect(find.textContaining('11 + $save = ${11 + save}'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Avvelenato: svantaggio alle prove, non ai tiri salvezza; solo con lo stato acceso', (t) async {
    final c = savedFrom(readyDraft('CLS005'), _srd).withState(const GameState(conditions: {'CND005': ''}));
    for (final on in [false, true]) {
      await pumpSheet(t, c, size: const Size(390, 3000), overrides: [gameStateProvider.overrideWithValue(on)]);
      await _tap(t, 'sheet-ability-AST001');
      await _tap(t, 'why-roll');
await _die(t, 11);
      if (on) await _die(t, 5); // con svantaggio i dadi veri sono due
      expect(find.textContaining('5 + '), on ? findsOneWidget : findsNothing, reason: 'acceso: $on');
      expect(find.textContaining('vantaggio'), on ? findsWidgets : findsNothing, reason: 'acceso: $on');
    }
  });

  testWidgets('Taverna: classe e PF; attuali e barra solo con lo stato di gioco', (t) async {
    final c = savedFrom(readyDraft('CLS005'), _srd).withState(const GameState(damage: 3));
    final data = await t.runAsync(loadCompendium);
    for (final on in [false, true]) {
      await t.pumpWidget(const SizedBox());
      await pumpCharacterApp(t, FakeCharacterRepository()..seed(c), home: const CharactersPage(), compendium: data, overrides: [gameStateProvider.overrideWithValue(on)]);
      expect(find.textContaining('Guerriero 1'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), on ? findsOneWidget : findsNothing);
      expect(find.textContaining(RegExp(r'^\d+/\d+$')), on ? findsOneWidget : findsNothing);
    }
  });
}
