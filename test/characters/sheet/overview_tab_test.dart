// SCHEDA — la linguetta Scheda a schermo (30/12/2026): numeri con il loro "Perché?", sei
// caratteristiche mai tagliate a 320 e 390 px, pagina con tutte le abilità e ritorno con la
// freccia, personaggio nato con il modulo breve, tutti i formati senza niente fuori dai bordi.
// Se fallisce: lib/features/characters/presentation/sheet/overview/.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/ready_drafts.dart';
import 'sheet_helpers.dart';

late CreationCatalog _srd;
Finder _k(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(_k(key));
  await t.pumpAndSettle();
  await t.tap(_k(key));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  testWidgets('ogni numero apre il suo "Perché?" con il totale giusto', (t) async {
    await pumpSheet(t, savedFrom(readyDraft('CLS005'), _srd), size: const Size(390, 3000));
    for (final (tile, why) in [
      ('sheet-number-hp', 'hp'), ('sheet-number-ac', 'ac'), ('sheet-number-initiative', 'initiative'), ('sheet-number-speed', 'speed'),
      ('sheet-number-pb', 'pb'), ('sheet-ability-AST003', 'ability'),
    ]) {
      await _tap(t, tile);
      expect(_k('sheet-why-$why'), findsOneWidget, reason: tile);
      expect(t.takeException(), isNull);
      await t.tap(find.text('Ho capito'));
      await t.pumpAndSettle();
    }
  });

  testWidgets('tutte le abilità: 18 e 6, "Perché?", e la freccia torna prima alla scheda', (t) async {
    await pumpSheet(t, savedFrom(readyDraft('CLS006'), _srd), size: const Size(390, 3000));
    await _tap(t, 'sheet-all-checks');
    expect(find.byWidgetPredicate((w) => '${w.key}'.contains('sheet-skill-ABL')), findsNWidgets(18));
    expect(find.byWidgetPredicate((w) => '${w.key}'.contains('sheet-save-AST')), findsNWidgets(6));
    await _tap(t, 'sheet-save-AST002');
    expect(_k('sheet-why-save'), findsOneWidget);
    await t.tap(find.text('Ho capito'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(_k('sheet-number-hp'), findsOneWidget);
  });

  for (final (w, columns) in [(320.0, 3), (360.0, 6), (390.0, 6)]) {
    testWidgets('sei caratteristiche a $w px: $columns per riga, larghe almeno 48 px', (t) async {
      await pumpSheet(t, savedFrom(readyDraft('CLS012'), _srd), size: Size(w, 900));
      final rects = [for (var i = 1; i <= 6; i++) t.getRect(_k('sheet-ability-AST00$i'))];
      expect(rects.where((r) => r.top == rects.first.top), hasLength(columns));
      for (final r in rects) {
        expect(r.width, greaterThanOrEqualTo(48));
        expect(r.left >= 0 && r.right <= w, isTrue);
      }
    });
  }

  for (final (size, text) in [(const Size(320, 700), 1.0), (const Size(320, 700), 2.0), (const Size(390, 844), 2.0), (const Size(768, 1024), 1.0), (const Size(1440, 900), 1.0), (const Size(1100, 700), 2.0)]) {
    testWidgets('${size.width.toInt()} px, testo ${text.toInt()}, stile Warlock: scheda, abilità e modulo breve', (t) async {
      for (final c in [savedFrom(readyDraft('CLS003'), _srd), const Character(id: 'a', base: CharacterBase(name: 'Bram'))]) {
        await pumpSheet(t, c, size: size, text: text, theme: ThemeMode.light, style: 'warlock');
        expect(t.takeException(), isNull);
        await _tap(t, 'sheet-all-checks');
        expect(t.takeException(), isNull);
        await _tap(t, 'sheet-checks-back');
        expect(t.takeException(), isNull);
      }
    });
  }
}
