// Regole del compendio (29/12/2026, v0.111): TUTTE le voci REG si aprono a 320 px con il testo
// al 100% e al 200%, e a 1280 px, in tema scuro e chiaro, in italiano e in inglese, senza errori
// né testo fuori dallo schermo. Le regole senza calcolo mostrano "Senza calcolo" e il motivo.
// Se fallisce: presentation/entry_facts.dart (caso 'rule') o le voci in tool/compendium/source/rules.json.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

CompendiumData _data() {
  final m = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;
  return CompendiumData([
    for (final v in m.values)
      CompendiumPack.fromJson(jsonDecode(File('assets/compendium/${(v as Map)['file']}').readAsStringSync()) as Map<String, Object?>),
  ]);
}

Widget _app(CompendiumData data, String id, {required bool light, required String lang, required double scale}) =>
    ProviderScope(
      overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue(null)],
      child: MaterialApp(
        theme: buildAppTheme(light: light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(child: EntryView(entry: data.byId[id]!, nameOf: entryNamesIn(data.byId.values, lang))),
        ),
      ),
    );

void main() {
  final data = _data();
  final ids = [for (final e in data.byId.values) if (e.type == 'rule' && e.id.startsWith('REG')) e.id]..sort();

  test('le regole REG sono 148', () => expect(ids.length, 148)); // + REG141-144 (Parte 3), REG145-147 (creazione), REG148 (Arti marziali)

  for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (1280.0, 1.0)]) {
    for (final light in [false, true]) {
      for (final lang in ['it', 'en']) {
        testWidgets('${width.toInt()} px, testo ${(scale * 100).toInt()}%, ${light ? 'chiaro' : 'scuro'}, $lang', (t) async {
          SharedPreferences.setMockInitialValues({});
          t.view.physicalSize = Size(width, 6000);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          for (final id in ids) {
            await t.pumpWidget(_app(data, id, light: light, lang: lang, scale: scale));
            await t.pump();
            expect(t.takeException(), isNull, reason: '$id: errore o testo fuori dallo schermo');
          }
        });
      }
    }
  }

  testWidgets('Teletrasporto (REG104) mostra "Senza calcolo" e il motivo', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(400, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(data, 'REG104', light: false, lang: 'it', scale: 1));
    await t.pump();
    expect(find.textContaining('Senza calcolo', findRichText: true), findsWidgets);
    expect(find.textContaining('non c\'è un numero da calcolare', findRichText: true), findsWidgets);
  });
}
