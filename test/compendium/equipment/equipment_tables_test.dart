// Parte 3 del compendio al 100% (29/12/2026): equipaggiamento dall'SRD 5.2.1 pp. 100–103.
// - 24 oggetti nuovi (8 cavalcature, 9 finimenti e veicoli da tiro, 7 navi) con prezzo e dati nei
//   campi e l'icona del loro gruppo; si mettono nella borsa come gli altri (tipo item);
// - 10 tabelle (EQT001–010) con l'icona EQG del gruppo e tabelle vere nel testo;
// - Monili: 100 righe in IT ed EN e il pulsante Tira, che segue Torre > Gameplay;
// - navi: velocità in km/h o mph secondo Torre > Lingua.
// Se fallisce: tool/compendium/source/objects/ (eqt*, obj095–118), domain/roll_table.dart,
// presentation/equipment/roll_table_section.dart, presentation/vehicle_facts.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/compendium/domain/roll_table.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
import 'package:atlaslantern_flutter/core/format/atlas_formats.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/provider/settings_provider.dart';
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

String _id(String p, int n) => '$p${n.toString().padLeft(3, '0')}';

void main() {
  final data = _data();
  final tables = [for (var i = 1; i <= 10; i++) data.byId[_id('EQT', i)]];
  final added = [for (var i = 95; i <= 118; i++) data.byId[_id('OBJ', i)]];

  test('10 tabelle e 24 oggetti, approvati, con icona del gruppo (scura e chiara) e testo IT/EN', () {
    for (final (i, e) in tables.indexed) {
      expect(e, isNotNull);
      expect(e!.type, 'equipment_table');
      expect(e.data['icon'], _id('EQG', i + 1));
    }
    for (final e in [...tables, ...added]) {
      expect(e!.isApproved, isTrue, reason: e.id);
      expect(e.textIn('it'), isNotNull, reason: e.id);
      expect(e.textIn('en'), isNotNull, reason: e.id);
      for (final dir in ['items', 'items_light']) {
        expect(File('assets/models/$dir/${e.data['icon']}.png').existsSync(), isTrue, reason: '${e.id} $dir');
      }
    }
    expect(added.map((e) => e!.data['category']).toSet(), vehicleCategoryCodes.toSet());
    expect(added.every((e) => isInventoryItem(e!)), isTrue, reason: 'si mettono nella borsa');
  });

  test('prezzi e dati dai campi (SRD)', () {
    final byEn = {for (final e in added) e!.name['en']: e.data};
    expect(byEn['Warhorse']!['priceCp'], 40000);
    expect(byEn['Elephant']!['carryLb'], 1320);
    expect(byEn['Feed (per day)']!['priceCp'], 5);
    expect(byEn['Airship']!['speedMph'], 8);
    expect(byEn['Galley']!.containsKey('passengers'), isFalse);
    expect(byEn['Rowboat']!['weightLb'], 100);
    expect(data.byId['EQT003']!.data['prices'], containsPair('aristocratic', 1000));
  });

  test('Monili: 100 righe in ogni lingua, ogni risultato del d100 trova la sua', () {
    final t = data.byId['EQT007']!;
    expect(rollTableFaces(t), 100);
    for (final lang in ['it', 'en']) {
      expect(rollTableProblems(t.textIn(lang)!, 100), isEmpty, reason: lang);
    }
    expect(rollTableRow(t.textIn('it')!, 1), ['Una mano di goblin mummificata']);
    expect(rollTableRow(t.textIn('en')!, 100)!.single, isNotEmpty);
    expect(rollTableRow('| **d6** | **X** |\n| --- | --- |\n| 1-3 | a |\n| 4–6 | b |', 5), ['b']);
  });

  test('velocità delle navi: km/h (1 miglio = 1,5 km) o mph', () {
    expect(formatTravelSpeed(8), '12 km/h');
    expect(formatTravelSpeed(1.5), '2,25 km/h');
    expect(formatTravelSpeed(2.5, unit: lengthFeet, locale: 'en'), '2.5 mph');
  });

  Future<void> pump(WidgetTester t, String id, {double width = 412, double scale = 1, bool light = false, String lang = 'it'}) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = Size(width, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(overrides: [
      compendiumProvider.overrideWith((ref) async => data),
      preferencesUidProvider.overrideWithValue('u1'),
    ]);
    addTearDown(c.dispose);
    await c.read(settingsControllerProvider.notifier).setDiceMode(DiceMode.automatic);
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(light: light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(size: Size(width, 2400), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[id]!))),
        ),
      ),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('Monili: Tira (automatico) mostra la riga del risultato', (t) async {
    await pump(t, 'EQT007');
    final l = await AppLocalizations.delegate.load(const Locale('it'));
    final button = find.byKey(const Key('roll-table'));
    expect(t.getSize(button).height, greaterThanOrEqualTo(48));
    await t.ensureVisible(button);
    await t.tap(button);
    // Lo storico dei tiri si salva sul dispositivo (lavoro asincrono vero): gli si dà tempo.
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.textContaining(l.compRollTableResult(1).replaceAll('1', '')), findsOneWidget);
    expect(find.text(l.commonUnderstood), findsOneWidget);
  });

  testWidgets('nave: dati in km/h, CA, PF e soglia; niente Tira', (t) async {
    await pump(t, 'OBJ116'); // Nave a vela
    expect(find.textContaining('3 km/h', findRichText: true), findsWidgets);
    expect(find.byKey(const Key('roll-table')), findsNothing);
  });

  for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (1280.0, 1.0)]) {
    for (final light in [false, true]) {
      for (final lang in ['it', 'en']) {
        testWidgets('${width.toInt()} px, testo ${(scale * 100).toInt()}%, ${light ? 'chiaro' : 'scuro'}, $lang: niente fuori schermo', (t) async {
          for (final e in [...tables, added.first, added.last]) {
            await pump(t, e!.id, width: width, scale: scale, light: light, lang: lang);
            expect(t.takeException(), isNull, reason: e.id);
          }
        });
      }
    }
  }
}
