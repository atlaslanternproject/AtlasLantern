// Tabelle vere nelle schede (24/12/2026): TUTTE le voci con tabelle si aprono a 320 px con
// il testo al 100% e al 200%, e a 1280 px, in tema scuro e chiaro, in italiano e in inglese:
// nessun errore, niente esce dallo schermo, nessun "|" o "---" visibile, e il lettore di
// schermo legge le celle con la loro intestazione.
// Se fallisce: core/widgets/tables/ (componente AtlasTable) o presentation/entry_text.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/text_blocks.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

/// Testo visibile con ancora la sintassi delle tabelle.
bool _rawTable(Widget w) {
  if (w is! RichText) return false;
  final t = w.text.toPlainText();
  return t.contains('| ') || t.contains(' |') || t.contains('---');
}

void main() {
  final data = _data();
  final ids = [
    for (final e in data.byId.values)
      if (e.text.values.any((t) => parseTextBlocks(t).any((b) => b is TextTable))) e.id,
  ]..sort();

  // + 8 tabelle dell'equipaggiamento (29/12/2026, Parte 3).
  test('le voci con tabelle sono 28 (13 + 2 classi + 5 sottoclassi + 8 equipaggiamento)', () => expect(ids.length, 28));

  for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (1280.0, 1.0)]) {
    for (final light in [false, true]) {
      for (final lang in ['it', 'en']) {
        testWidgets('${width.toInt()} px, testo ${(scale * 100).toInt()}%, tema ${light ? 'chiaro' : 'scuro'}, $lang: tabelle vere senza errori',
            (t) async {
          SharedPreferences.setMockInitialValues({});
          t.view.physicalSize = Size(width, 4000);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          for (final id in ids) {
            await t.pumpWidget(ProviderScope(
              overrides: [
                compendiumProvider.overrideWith((ref) async => data),
                preferencesUidProvider.overrideWithValue(null),
              ],
              child: MaterialApp(
                theme: buildAppTheme(light: light),
                locale: Locale(lang),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: EntryView(entry: data.byId[id]!, nameOf: entryNamesIn(data.byId.values, lang)),
                  ),
                ),
              ),
            ));
            await t.pump();
            expect(t.takeException(), isNull, reason: '$id: errore o testo fuori dallo schermo');
            expect(find.byWidgetPredicate(_rawTable), findsNothing, reason: '$id: si vede ancora "|" o "---"');
          }
        });
      }
    }
  }

  testWidgets('lettore di schermo: Teletrasporto legge cella e intestazione', (t) async {
    SharedPreferences.setMockInitialValues({});
    final h = t.ensureSemantics();
    t.view.physicalSize = const Size(1280, 4000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue(null)],
      child: MaterialApp(
        theme: buildAppTheme(light: false),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId['SPL322']!))),
      ),
    ));
    await t.pump();
    expect(find.bySemanticsLabel('Familiarità: Visto occasionalmente'), findsOneWidget);
    expect(find.bySemanticsLabel('Sul bersaglio: 54–00'), findsOneWidget);
    expect(find.semantics.byFlag(SemanticsFlag.isHeader), findsWidgets);
    h.dispose();
  });
}
