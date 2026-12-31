// Scheda in PDF: la pagina (31/12/2026). Dal menu della scheda; le 12 classi senza testi che escono
// dai riquadri (telefono, computer, 320 punti con il testo al 150%); fogli, scelte e file.
// Se fallisce: presentation/sheet/pdf/.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/sheet/pdf/paper_parts.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/sheet/pdf/pdf_export.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../creation/creation_helpers.dart' show loadCompendium;
import '../../creation/ready_drafts.dart';
import '../page_harness.dart';
import '../sheet/sheet_helpers.dart';

late CreationCatalog _srd;
Finder _k(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(_k(key));
  await t.pumpAndSettle();
  await t.tap(_k(key));
  await t.pumpAndSettle();
}

Future<FakeCharacterRepository> _open(WidgetTester t, Character c, {Size size = const Size(390, 844), double text = 1}) async {
  final repo = FakeCharacterRepository()..seed(c);
  final data = await t.runAsync(() => loadCompendium());
  await t.pumpWidget(const SizedBox());
  await pumpCharacterApp(t, repo, initial: '/characters/${c.id}/pdf', size: size, textScale: text, compendium: data);
  await t.pumpAndSettle();
  return repo;
}

Character _full() {
  final c = savedFrom(readyDraft('CLS011', name: 'Un nome lungo quaranta caratteri precisi'), _srd);
  const long = 'Un testo molto lungo che prova a uscire dal suo riquadro sulla scheda. ';
  return c.copyWith(
    base: c.base.copyWith(story: {for (final k in ['personality', 'ideals', 'bonds', 'flaws', 'backstory', 'allies', 'appearance', 'age', 'height', 'hair']) k: long * (k.length > 6 ? 40 : 1)}),
  );
}

void main() {
  setUpAll(() async {
    _srd = await srdCatalog();
    // Caratteri veri: quello delle prove è largo il doppio e i riquadri della carta non crescono.
    for (final (family, files) in [('Alegreya', ['alegreya/Alegreya-400', 'alegreya/Alegreya-700']), ('Cinzel', ['cinzel/Cinzel-400', 'cinzel/Cinzel-700'])]) {
      final l = FontLoader(family);
      for (final f in files) {
        l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync())));
      }
      await l.load();
    }
  });

  testWidgets('dal menu della scheda alla pagina e ritorno; il personaggio non cambia', (t) async {
    final c = savedFrom(readyDraft('CLS012'), _srd);
    final repo = await pumpSheet(t, c);
    await _tap(t, 'character-menu');
    await _tap(t, 'character-pdf');
    expect(find.text('Cosa includere'), findsOneWidget);
    expect(find.byType(PaperSheet), findsNWidgets(3));
    expect(repo.writes, 0);
  });

  testWidgets('scelte: borsa in più, bianco e nero, senza fogli non si scarica', (t) async {
    await _open(t, savedFrom(readyDraft('CLS005'), _srd));
    await _tap(t, 'pdf-part-bag');
    expect(find.byType(PaperSheet), findsNWidgets(4));
    expect(find.text('4. Borsa'), findsOneWidget);
    await _tap(t, 'pdf-color-mono');
    expect(t.widget<PaperSheet>(find.byType(PaperSheet).first).colors.main, const Color(0xFF000000));
    for (final p in ['sheet', 'story', 'spells', 'bag']) {
      await _tap(t, 'pdf-part-$p');
    }
    expect(find.byType(PaperSheet), findsNothing);
    expect(find.text('Scegli almeno una pagina.'), findsOneWidget);
    expect(t.widget<FilledButton>(_k('pdf-save')).onPressed, isNull);
  });

  testWidgets('le 12 classi: niente esce dai riquadri', (t) async {
    for (final cls in _srd.idsOf('class')) {
      await _open(t, savedFrom(readyDraft(cls), _srd));
      expect(t.takeException(), isNull, reason: cls);
      expect(find.byType(PaperSheet), findsNWidgets(3), reason: cls);
    }
  });

  for (final (name, size, text) in [('computer', const Size(1440, 900), 1.0), ('320 punti, testo al 150%', const Size(320, 640), 1.5)]) {
    testWidgets('testi lunghissimi: $name', (t) async {
      await _open(t, _full(), size: size, text: text);
      await _tap(t, 'pdf-part-bag');
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('personaggio nato con il modulo breve: i fogli si aprono, vuoti dove non si sa', (t) async {
    await _open(t, const Character(id: 'a', base: CharacterBase(name: 'Prova', abilities: {Ast.str: 10, Ast.dex: 10, Ast.con: 10, Ast.int_: 10, Ast.wis: 10, Ast.cha: 10})));
    expect(t.takeException(), isNull);
    expect(find.byType(PaperSheet), findsNWidgets(3));
  });

  testWidgets('il file: un\'immagine per foglio', (t) async {
    await _open(t, savedFrom(readyDraft('CLS011'), _srd));
    final key = t.widget<RepaintBoundary>(find.descendant(of: _k('pdf-sheet-0'), matching: find.byType(RepaintBoundary)).first).key! as GlobalKey;
    final bytes = (await t.runAsync(() => pdfOf([key], title: 'Prova')))!;
    final s = latin1.decode(bytes);
    expect(s, contains('/Width 1985 /Height 2808'));
    expect(bytes.length, lessThan(3 * 1024 * 1024));
  });
}
