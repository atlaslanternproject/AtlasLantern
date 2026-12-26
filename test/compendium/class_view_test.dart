// Scheda di una CLASSE (24/12/2026): righe dei dati (Dado Vita, punti ferita, competenze,
// equipaggiamento con i nomi delle voci) e tabella dei livelli 1–20 con il componente comune
// AtlasTable; tutte le classi a 320 px (testo 100% e 200%) e a 1280 px, IT ed EN, temi
// scuro e chiaro, senza errori né testo fuori dallo schermo.
// Se fallisce: presentation/class_facts.dart, class_level_table.dart o i dati delle classi.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/class_level_table.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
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

void main() {
  final data = _data();
  final classes = data.byId.values.where((e) => e.type == classType).toList()..sort((a, b) => a.id.compareTo(b.id));
  final subclasses = data.byId.values.where((e) => e.type == subclassType).toList()..sort((a, b) => a.id.compareTo(b.id));

  test('classi e sottoclassi tutte approvate (26/12/2026): utenti e ospiti le vedono', () {
    expect(classes, hasLength(12));
    expect(subclasses, hasLength(12));
    expect([...classes, ...subclasses].where((e) => !e.isApproved), isEmpty);
  });

  test('sottoclasse: classe, privilegi per livello e incantesimi con i nomi del compendio', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    Map<String, String> facts(String id) => {
          for (final (k, v) in entryFacts(l10n, data.byId[id]!, AtlasFormats(const RegionalSettings(), 'it'), nameOf: entryNamesIn(data.byId.values, 'it'))) k: v,
        };
    final life = facts('SCL003');
    expect(life['Classe'], 'Chierico');
    expect(life['Privilegi al 3° livello'], contains('Discepolo della vita'));
    expect(life['Incantesimi sempre preparati'], startsWith('3° livello: '));
    expect(life['Incantesimi sempre preparati'], isNot(contains('SPL')));
    expect(facts('SCL004')['Terra arida'], contains('9° livello: '));
    expect(facts('SCL010')['Preda del cacciatore (3° livello)'], 'uno a scelta tra Sterminatore di colossi / Devastatore dell\'orda; si può cambiare dopo un riposo breve o lungo');
  });

  testWidgets('ogni sottoclasse ha la SUA icona SCL (26/12/2026), scura e chiara, non quella della classe', (t) async {
    for (final e in subclasses) {
      expect(File('assets/models/items/${e.id}.png').existsSync(), isTrue, reason: e.id);
      expect(File('assets/models/items_light/${e.id}.png').existsSync(), isTrue, reason: e.id);
      await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: EntryIcon(entry: e)));
      expect(t.widget<ItemIcon>(find.byType(ItemIcon)).itemId, e.id);
    }
  });

  test('ogni classe ha la sua icona CLS, scura e chiara', () {
    for (final e in classes) {
      expect(File('assets/models/items/${e.id}.png').existsSync(), isTrue, reason: e.id);
      expect(File('assets/models/items_light/${e.id}.png').existsSync(), isTrue, reason: e.id);
    }
  });

  test('righe dei dati del Bardo in italiano, con i nomi delle voci collegate', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    final bard = data.byId['CLS002']!;
    final facts = {for (final (k, v) in entryFacts(l10n, bard, AtlasFormats(const RegionalSettings(), 'it'), nameOf: entryNamesIn(data.byId.values, 'it'))) k: v};
    expect(facts['Dado Vita'], 'd8');
    expect(facts['Punti ferita al 1° livello'], '8 + modificatore di Costituzione');
    expect(facts['Punti ferita ai livelli successivi'], '1d8 (o 5) + modificatore di Costituzione');
    expect(facts['Competenze nelle abilità'], '3 abilità qualsiasi a scelta');
    expect(facts['Competenza negli strumenti'], '3 a scelta tra: strumenti musicali');
    expect(facts['Equipaggiamento A'], contains('1 a scelta tra: strumenti musicali'));
    expect(facts['Equipaggiamento A'], isNot(contains('ARM002')));
    expect(facts['Incantatore'], 'incantesimi fino al 9° livello');
  });

  test('scelte dei privilegi come dati: Ordine divino del Chierico e Colpo brutale del Barbaro', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    Map<String, String> facts(String id) => {
          for (final (k, v) in entryFacts(l10n, data.byId[id]!, AtlasFormats(const RegionalSettings(), 'it'))) k: v,
        };
    expect(facts('CLS003')['Ordine divino (1° livello)'], 'uno a scelta tra Protettore / Taumaturgo; permanente');
    expect(facts('CLS001')['Colpo brutale (9° livello)'],
        'Si sceglie a ogni uso tra: Colpo violento, Colpo spaccaossa. Effetti insieme: 1 dal 9° livello, 2 dal 17° livello');
    expect(facts('CLS001')['Colpo brutale migliorato (13° livello)'],
        'Si sceglie a ogni uso tra: Colpo sbalorditivo, Colpo di scissione, insieme agli effetti di Colpo brutale');
    final druid = ClassData.fromData(data.byId['CLS004']!.data)!;
    expect(druid.choices.map((c) => (c.feature, c.level)), [('primalOrder', 1), ('wildShape', 2), ('elementalFury', 7)]);
    expect(facts('CLS005')['Stile di combattimento (1° livello)'], 'un Talento Stile di combattimento a scelta; si può cambiare quando sali di livello');
    expect(facts('CLS006')['Colpo astuto (5° livello)'], 'Si sceglie a ogni uso tra: Veleno, Inciampo, Ritirata. Effetti insieme: 1 dal 5° livello, 2 dall\'11° livello');
    expect(facts('CLS008')['Competenza nelle armi'], 'Armi semplici e armi da guerra con la proprietà leggera');
    expect(facts('CLS007')['Equipaggiamento A'], contains('Libro degli incantesimi'));
    expect(facts('CLS008')['Equipaggiamento A'], contains('lo stesso scelto sopra'));
    expect(facts('CLS009')['Stile di combattimento (2° livello)'], 'un Talento Stile di combattimento a scelta o Guerriero benedetto; permanente');
    expect(facts('CLS011')['Metamagia (2° livello)'], startsWith('2 dal 2° livello, 4 dal 10° livello, 6 dal 17° livello, a scelta tra: '));
    expect(facts('CLS012')['Suppliche occulte (1° livello)'], allOf(startsWith('quante indica la colonna Suppliche occulte'), contains('Lama divoratrice (12°+)')));
  });

  test('Monaco: Movimento senza armatura in metri con il segno +', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    final (header, rows) = classTableRows(l10n, ClassData.fromData(data.byId['CLS008']!.data)!, 'it', AtlasFormats(const RegionalSettings(), 'it'));
    final col = header.indexOf('Movimento senza armatura');
    expect(rows[0][col], '—');
    expect(rows[1][col], startsWith('+'));
  });

  test('tabella del Warlock: Slot incantesimo e Livello degli slot, niente colonne di slot per livello', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    final (header, rows) = classTableRows(l10n, ClassData.fromData(data.byId['CLS012']!.data)!, 'it', AtlasFormats(const RegionalSettings(), 'it'));
    expect(header, ['Livello', 'Bonus di competenza', 'Privilegi di classe', 'Suppliche occulte', 'Trucchetti', 'Incantesimi preparati', 'Slot incantesimo', 'Livello degli slot']);
    expect(rows[10].skip(6), ['3', '5']);
  });

  test('tabella del Druido: 20 righe, colonne uguali in IT ed EN, slot fino al 9°', () async {
    for (final lang in ['it', 'en']) {
      final l10n = await AppLocalizations.delegate.load(Locale(lang));
      final c = ClassData.fromData(data.byId['CLS004']!.data)!;
      final (header, rows) = classTableRows(l10n, c, lang, AtlasFormats(const RegionalSettings(), lang));
      expect(header, hasLength(3 + 1 + 2 + 9), reason: lang);
      expect(rows, hasLength(20));
      expect(rows.every((r) => r.length == header.length), isTrue);
      expect(rows[0].take(4), ['1', '+2', lang == 'it' ? 'Incantesimi, Druidico, Ordine primordiale' : rows[0][2], '—']);
      expect(rows[19][1], '+6');
    }
  });

  for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (1280.0, 1.0)]) {
    for (final light in [false, true]) {
      for (final lang in ['it', 'en']) {
        testWidgets('classi a ${width.toInt()} px, testo ${(scale * 100).toInt()}%, ${light ? 'chiaro' : 'scuro'}, $lang', (t) async {
          SharedPreferences.setMockInitialValues({});
          t.view.physicalSize = Size(width, 6000);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          for (final e in classes) {
            await t.pumpWidget(ProviderScope(
              overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue(null)],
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
                  body: SingleChildScrollView(child: EntryView(entry: e, nameOf: entryNamesIn(data.byId.values, lang))),
                ),
              ),
            ));
            await t.pump();
            expect(t.takeException(), isNull, reason: '${e.id}: errore o testo fuori dallo schermo');
            expect(find.byType(ClassLevelTable), findsOneWidget, reason: e.id);
          }
          for (final e in subclasses) {
            await t.pumpWidget(ProviderScope(
              overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue(null)],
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
                  body: SingleChildScrollView(child: EntryView(entry: e, nameOf: entryNamesIn(data.byId.values, lang))),
                ),
              ),
            ));
            await t.pump();
            expect(t.takeException(), isNull, reason: '${e.id}: errore o testo fuori dallo schermo');
          }
        });
      }
    }
  }
}
