// Mostri e creature (Parte 4, 29/12/2026): le 102 schede SRD (CRE001–102) dal file di Yato
// (risorse/animali_srd), con i testi inglesi dell'SRD; icone CRT; filtri; Tira; scheda a 320 px.
// Se fallisce: tool/compendium/source/monsters.json, lib/compendium/domain/monster*.dart,
// lib/compendium/presentation/monster/.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_filters.dart';
import 'package:atlaslantern_flutter/compendium/domain/monster.dart';
import 'package:atlaslantern_flutter/compendium/domain/monster_attack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/dice/dice_mode.dart';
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

void main() {
  final data = _data();
  final all = [for (final e in data.byId.values) if (e.type == monsterType) e]..sort((a, b) => a.id.compareTo(b.id));

  test('102 creature SRD, approvate, nella categoria Mostri, con icona CRT scura e chiara', () {
    expect(all.length, 102);
    expect(all.first.id, 'CRE001');
    expect(all.last.id, 'CRE102');
    for (final e in all) {
      expect(e.isApproved, isTrue, reason: e.id);
      expect(CompendiumCategory.of(e), CompendiumCategory.monsters);
      expect('${e.data['icon']}', startsWith('CRT'), reason: e.id);
      for (final dir in ['items', 'items_light']) {
        expect(File('assets/models/$dir/${e.data['icon']}.png').existsSync(), isTrue, reason: '${e.id} $dir');
      }
      expect(e.name['it'], isNotEmpty);
      expect(e.name['en'], isNotEmpty);
      expect((e.data['en'] as Map)['azioni'], isNotEmpty, reason: e.id);
      expect(monsterSize(e), isNotNull, reason: e.id);
      expect(monsterKind(e), isNotNull, reason: e.id);
      expect(monsterCr(e), isNotNull, reason: e.id);
    }
  });

  test('dati letti dai campi: alce, imp, sciame', () {
    final elk = all.first;
    expect((elk.name['it'], elk.name['en']), ('Alce', 'Elk'));
    expect((monsterSize(elk), monsterKind(elk), monsterCr(elk)), ('large', 'beast', 0.25));
    expect(wildShapeMinLevel(elk), 2);
    final imp = all.firstWhere((e) => e.name['en'] == 'Imp');
    expect((monsterSize(imp), monsterKind(imp)), ('tiny', 'fiend'));
    expect(monsterMovesOf(imp), {'fly'});
    final swarm = all.firstWhere((e) => e.name['it'] == 'Sciame di insetti');
    expect((isSwarm(swarm), monsterSize(swarm), monsterKind(swarm)), (true, 'medium', 'beast'));
    expect(wildShapeMinLevel(swarm), isNull, reason: 'sciami senza Forma selvatica: DA-CONFERMARE');
  });

  test('filtri: famigli, Forma selvatica, volo, grado di sfida; si salvano e si rileggono', () {
    int count(MonsterFilters m) => all.where(EntryFilters(monster: m).matches).length;
    expect(count(const MonsterFilters(familiar: true)), 24);
    expect(count(const MonsterFilters(wildShapeLevel: 2)), 39);
    expect(count(const MonsterFilters(wildShapeLevel: 8)), 64);
    expect(count(const MonsterFilters(move: 'fly')), greaterThan(10));
    expect(count(const MonsterFilters(cr: '1/4', size: 'large')), greaterThan(0));
    const f = EntryFilters(monster: MonsterFilters(cr: '2', kind: 'beast', wildShapeLevel: 4, familiar: false));
    expect(EntryFilters.fromMap(f.toMap()), f);
    expect(f.active, 4);
    expect(EntryFilters(monster: const MonsterFilters(familiar: true)).matches(data.byId['SPL062']!), isFalse);
  });

  test('ogni azione con un attacco o dadi di danno ha qualcosa da tirare, in IT e in EN', () {
    var rolls = 0;
    for (final e in all) {
      for (final lang in ['it', 'en']) {
        for (final key in ['azioni', 'azioni_bonus', 'reazioni']) {
          for (final (name, text) in monsterList(e, key, lang)) {
            final a = parseMonsterAttack(text);
            final hasRoll = RegExp(r'Tiro per colpire|Attack Roll').hasMatch(text);
            if (hasRoll) expect(a?.bonus, isNotNull, reason: '${e.id} $lang $name');
            if (a != null && lang == 'it') rolls++;
          }
        }
      }
      // stessi attacchi in IT e in EN
      final it = [for (final (_, t) in monsterList(e, 'azioni', 'it')) parseMonsterAttack(t)?.bonus];
      final en = [for (final (_, t) in monsterList(e, 'azioni', 'en')) parseMonsterAttack(t)?.bonus];
      expect(it, en, reason: e.id);
    }
    expect(rolls, greaterThan(100));
  });

  test('collegamenti: famigli → Trova famiglio, cavalcature ↔ oggetti', () {
    final cat = all.firstWhere((e) => e.name['en'] == 'Cat');
    expect(cat.links, containsAll(['SPL062', 'SPL201', 'CLS004']));
    final camel = all.firstWhere((e) => e.name['en'] == 'Camel');
    expect(camel.links, contains('OBJ095'));
    expect(data.byId['OBJ095']!.links, contains(camel.id));
  });

  Future<void> pump(WidgetTester t, String id, {double width = 412, double scale = 1, bool light = false, String lang = 'it'}) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = Size(width, 3000);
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
          data: MediaQueryData(size: Size(width, 3000), textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[id]!))),
        ),
      ),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('scheda: CA, PF, caratteristiche, azioni; Tira mostra il risultato', (t) async {
    final l = await AppLocalizations.delegate.load(const Locale('it'));
    await pump(t, 'CRE001');
    expect(find.text(l.monsterAc), findsOneWidget);
    expect(find.text('11 (2d10)'), findsOneWidget);
    expect(find.textContaining('Sfondamento', findRichText: true), findsOneWidget);
    final roll = find.byKey(const Key('monster-roll-azioni-0'));
    expect(t.getSize(roll).height, greaterThanOrEqualTo(48));
    await t.ensureVisible(roll);
    await t.tap(roll);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    expect(find.textContaining('Per colpire:'), findsOneWidget);
    expect(find.text(l.spellRollNotApplied), findsOneWidget);
  });

  for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (1280.0, 1.0)]) {
    for (final light in [false, true]) {
      for (final lang in ['it', 'en']) {
        testWidgets('${width.toInt()} px, testo ${(scale * 100).toInt()}%, ${light ? 'chiaro' : 'scuro'}, $lang: le 102 schede senza errori', (t) async {
          for (final e in all) {
            await pump(t, e.id, width: width, scale: scale, light: light, lang: lang);
            expect(t.takeException(), isNull, reason: e.id);
          }
        });
      }
    }
  }
}
