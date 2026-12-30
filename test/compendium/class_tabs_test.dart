// Scheda di una CLASSE a linguette (mockup 28/12/2026): Tabella, Privilegi, Suppliche/Metamagia
// solo se la classe le ha, Sottoclassi, Incantesimi solo per gli incantatori. Privilegi in righe
// chiuse che si aprono al tocco con il testo IDENTICO; la ricerca apre la riga giusta (focus);
// sottoclassi che si aprono nella loro scheda; ogni linguetta di ogni classe a 320 px con testo
// al 200% e a 1280 px, temi scuro e chiaro, IT ed EN, senza errori.
// Se fallisce: presentation/class_view.dart, class_links.dart, domain/class_text.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/class_text.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/class_level_table.dart';
import 'package:atlaslantern_flutter/compendium/presentation/class_view.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_text.dart';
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

final _data0 = _data();

Future<void> _pump(WidgetTester t, CompendiumEntry e,
    {double width = 412, double scale = 1, bool light = false, String lang = 'it', String? focus}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = Size(width, 4000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox()); // ogni classe con un ProviderScope nuovo
  await t.pumpWidget(ProviderScope(
    overrides: [compendiumProvider.overrideWith((ref) async => _data0), preferencesUidProvider.overrideWithValue(null)],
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
        body: SingleChildScrollView(child: EntryView(entry: e, nameOf: entryNamesIn(_data0.byId.values, lang), focus: focus)),
      ),
    ),
  ));
  await t.pumpAndSettle();
}

/// Tocca una linguetta (la riga scorre di lato: prima la porta in vista).
Future<void> _tab(WidgetTester t, String name) async {
  final chip = find.byKey(Key('class-tab-$name'));
  await t.ensureVisible(chip);
  await t.pumpAndSettle();
  await t.tap(chip);
  await t.pumpAndSettle();
}

void main() {
  final warlock = _data0.byId['CLS012']!;
  final classes = _data0.byId.values.where((e) => e.type == 'class').toList()..sort((a, b) => a.id.compareTo(b.id));

  testWidgets('Warlock: cinque linguette; Barbaro senza Suppliche né Incantesimi', (t) async {
    await _pump(t, warlock);
    for (final label in ['Tabella', 'Privilegi', 'Suppliche occulte', 'Sottoclassi', 'Incantesimi']) {
      expect(find.widgetWithText(ChoiceChip, label), findsOneWidget, reason: label);
    }
    await _pump(t, _data0.byId['CLS001']!);
    expect(find.byKey(const Key('class-tab-options')), findsNothing);
    expect(find.byKey(const Key('class-tab-spells')), findsNothing);
    await _pump(t, _data0.byId['CLS011']!);
    expect(find.widgetWithText(ChoiceChip, 'Metamagia'), findsOneWidget);
  });

  testWidgets('Tabella: prima i livelli 1–20, poi "Dati della classe" chiusa; le suppliche solo contate', (t) async {
    await _pump(t, warlock);
    final data = find.byKey(const Key('class-row-data'));
    expect(t.getTopLeft(find.byType(ClassLevelTable)).dy, lessThan(t.getTopLeft(data).dy));
    expect(find.textContaining('Dado Vita:'), findsNothing, reason: 'chiusa');
    await t.tap(data);
    await t.pumpAndSettle();
    expect(find.textContaining('vedi Suppliche occulte', findRichText: true), findsOneWidget);
    expect(find.textContaining('Deflagrazione agonizzante', findRichText: true), findsNothing, reason: 'elenco nella sua linguetta');
    expect(find.textContaining('ABL0', findRichText: true), findsNothing, reason: 'nomi, non codici');
    expect(find.textContaining('AST0', findRichText: true), findsNothing);
    expect(find.textContaining('Carisma', findRichText: true), findsWidgets);
  });

  testWidgets('linguette in una riga sola che scorre di lato, alte 48 px, a 320 px e testo al 200%', (t) async {
    await _pump(t, warlock, width: 320, scale: 2);
    final rows = {for (final tab in ClassTab.values) t.getTopLeft(find.byKey(Key('class-tab-${tab.name}'))).dy};
    expect(rows, hasLength(1));
    for (final tab in ClassTab.values) {
      expect(t.getSize(find.byKey(Key('class-tab-${tab.name}'))).height, greaterThanOrEqualTo(48));
    }
    await _tab(t, 'spells');
    expect(t.widget<ChoiceChip>(find.byKey(const Key('class-tab-spells'))).selected, isTrue);
    expect(t.takeException(), isNull);
  });

  testWidgets('Privilegi: righe chiuse, il tocco apre il testo identico', (t) async {
    await _pump(t, warlock);
    await _tab(t, 'features');
    await t.pumpAndSettle();
    final parts = splitClassText(warlock.text['it']!);
    final cunning = parts.features.firstWhere((f) => f.title == 'Scaltrezza magica');
    expect(find.byType(EntryText), findsNothing, reason: 'tutte chiuse');
    await t.tap(find.text('Scaltrezza magica'));
    await t.pumpAndSettle();
    expect(t.widget<EntryText>(find.byType(EntryText)).text, cunning.bodyOf(warlock.text['it']!));
    expect(find.text('2°'), findsOneWidget);
  });

  testWidgets('ricerca: si apre sulla supplica trovata, già aperta', (t) async {
    final parts = splitClassText(warlock.text['it']!);
    final devil = parts.options.firstWhere((o) => o.title == 'Vista del diavolo');
    await _pump(t, warlock, focus: devil.key);
    final chip = t.widget<ChoiceChip>(find.byKey(const Key('class-tab-options')));
    expect(chip.selected, isTrue);
    expect(t.widget<EntryText>(find.byType(EntryText).last).text, devil.bodyOf(warlock.text['it']!));
  });

  testWidgets('Sottoclassi: Patrono immondo, si apre nella sua scheda', (t) async {
    await _pump(t, warlock);
    await _tab(t, 'subclasses');
    await t.pumpAndSettle();
    expect(find.text('Si sceglie al 3° livello.'), findsOneWidget);
    expect(find.byKey(const Key('class-link-SCL012')), findsOneWidget);
    expect(find.text('Sottoclasse · Warlock'), findsOneWidget);
    await t.tap(find.byKey(const Key('class-link-SCL012')));
    await t.pumpAndSettle();
    expect(find.text('Patrono immondo'), findsWidgets);
  });

  testWidgets('Incantesimi: gruppi chiusi per livello, solo della lista della classe', (t) async {
    final cantrips = _data0.byId.values.where((e) => e.type == 'spell' && e.data['level'] == 0).toList();
    final mine = cantrips.firstWhere((e) => (e.data['classes'] as List).contains('warlock'));
    final other = cantrips.firstWhere((e) => !(e.data['classes'] as List).contains('warlock'));
    await _pump(t, warlock);
    await _tab(t, 'spells');
    await t.pumpAndSettle();
    expect(find.text('Trucchetti'), findsOneWidget);
    expect(find.byKey(Key('class-link-${mine.id}')), findsNothing, reason: 'gruppo chiuso');
    await t.tap(find.text('Trucchetti'));
    await t.pumpAndSettle();
    expect(find.byKey(Key('class-link-${mine.id}')), findsOneWidget);
    expect(find.byKey(Key('class-link-${other.id}')), findsNothing);
  });

  for (final (width, scale) in [(320.0, 2.0), (1280.0, 1.0)]) {
    for (final light in [false, true]) {
      for (final lang in ['it', 'en']) {
        testWidgets('ogni linguetta di ogni classe a ${width.toInt()} px, testo ${(scale * 100).toInt()}%, ${light ? 'chiaro' : 'scuro'}, $lang', (t) async {
          for (final e in classes) {
            await _pump(t, e, width: width, scale: scale, light: light, lang: lang);
            for (final tab in ClassTab.values) {
              final chip = find.byKey(Key('class-tab-${tab.name}'));
              if (chip.evaluate().isEmpty) continue;
              await t.ensureVisible(chip);
              await t.pumpAndSettle();
              await t.tap(chip);
              await t.pumpAndSettle();
              // Apre la prima riga chiusa, se c'è (privilegi o dati della classe).
              for (final key in ['class-row-intro', 'class-row-data']) {
                final row = find.byKey(Key(key));
                if (row.evaluate().isEmpty) continue;
                await t.ensureVisible(row);
                await t.tap(row);
                await t.pumpAndSettle();
              }
              expect(t.takeException(), isNull, reason: '${e.id} ${tab.name}');
            }
          }
        });
      }
    }
  }
}
