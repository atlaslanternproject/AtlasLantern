// Scheda (26/12/2026, schema 2): le 6 caratteristiche con punteggio e modificatore (REG002)
// nella tabella comune AtlasTable; punteggi di Lucien (prova fissa) → 0, +2, +2, +2, +2, +4.
// Telefono stretto con testo al 200% e computer, tema scuro e chiaro, IT ed EN: niente esce
// dallo schermo. Se fallisce: lib/features/characters/presentation/sheet/abilities_table.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/sheet/abilities_table.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _lucien = {Ast.str: 10, Ast.dex: 14, Ast.con: 14, Ast.int_: 14, Ast.wis: 14, Ast.cha: 18};

Future<void> _pump(WidgetTester t, {required Size size, required double scale, required bool light, required String lang}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildAppTheme(light: light),
    locale: Locale(lang),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: const Scaffold(body: SingleChildScrollView(child: AbilitiesTable(scores: _lucien))),
  ));
  await t.pumpAndSettle();
}

String _all(WidgetTester t) => t.widgetList<RichText>(find.byType(RichText)).map((r) => r.text.toPlainText()).join(' | ');

void main() {
  testWidgets('Lucien: nomi, punteggi e modificatori', (t) async {
    await _pump(t, size: const Size(1280, 900), scale: 1, light: false, lang: 'it');
    final text = _all(t);
    for (final s in ['Forza (FOR)', 'Destrezza (DES)', 'Carisma (CAR)', '18', '+4', '+2']) {
      expect(text, contains(s));
    }
    expect(text, contains('Modificatore'));
  });

  for (final light in [false, true]) {
    for (final lang in ['it', 'en']) {
      for (final (name, size, scale) in [('telefono stretto 200%', const Size(320, 2400), 2.0), ('computer', const Size(1280, 900), 1.0)]) {
        testWidgets('$name, ${light ? 'chiaro' : 'scuro'}, $lang: nessun errore di disegno', (t) async {
          await _pump(t, size: size, scale: scale, light: light, lang: lang);
          expect(t.takeException(), isNull);
          expect(_all(t), contains(lang == 'it' ? 'Carisma (CAR)' : 'Charisma (CHA)'));
        });
      }
    }
  }
}
