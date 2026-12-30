// Biblioteca (correzioni del 09/12/2026, punto 1): i numeri sui riquadri vengono dai
// pacchetti VERI dell'app (339 incantesimi, 15 condizioni, 87 oggetti, 79 voci di Regole SRD,
// tutte approvate il 10/12/2026; dal 23/12/2026 anche 88 voci di equipaggiamento in Oggetti →
// 175, e 31 in Regole: REG038-050, proprietà e padronanze → 110; dal 23/12/2026 anche 7
// dotazioni → 182 oggetti e 19 lingue → 129 regole; dal 24/12/2026 17 talenti, 4 background
// e REG051-055 → 134 regole; dal 24/12/2026 (v0.92.1) 9 specie e REG056-064 → 143 regole; dal 26/12/2026 (v0.98) 12 classi, 12 sottoclassi e REG065-067 →
// 24 classi e 146 regole; dal 28/12/2026, mockup: Classi = solo le 12 classi, le sottoclassi
// dentro la loro classe; dal 29/12/2026, v0.111, 63 regole REG071-140 → 209; glossario 152; v0.113: 34 voci
// dell'equipaggiamento → 216 oggetti, REG142-144 → 212 regole; v0.122: REG145-147 → 215 regole), "In arrivo" solo
// dove la categoria è davvero vuota; le voci private approvate (membri del gruppo)
// si sommano, le bozze no. Se fallisce dopo aver cambiato le sorgenti: aggiornare
// i numeri qui sotto.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_browse.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/compendium_home_page.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<CompendiumPack> _realPacks() {
  final manifest = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;
  return [
    for (final v in manifest.values)
      CompendiumPack.fromJson(
        jsonDecode(File('assets/compendium/${(v as Map)['file']}').readAsStringSync()) as Map<String, Object?>,
      ),
  ];
}

CompendiumPack _private(EntryStatus status) => CompendiumPack(
  pack: 'spells_privato',
  source: EntrySource.privato,
  version: 1,
  entries: [
    CompendiumEntry(
      id: 'SPL900',
      slug: 'spell.prova',
      type: 'spell',
      source: EntrySource.privato,
      status: status,
      version: 1,
      name: const {'it': 'Prova', 'en': 'Test'},
    ),
  ],
);

void main() {
  test('numeri dai pacchetti veri: 339 incantesimi, 15 condizioni, 216 oggetti, 227 regole, 17 talenti, 4 background, 9 specie, 12 classi, 102 mostri, il resto vuoto', () {
    final counts = countByCategory(CompendiumData(_realPacks()).visible(includeDrafts: false));
    expect(counts[CompendiumCategory.spells], 339);
    expect(counts[CompendiumCategory.conditions], 15);
    expect(counts[CompendiumCategory.items], 216);
    expect(counts[CompendiumCategory.rules], 227); // 30/12/2026: approvate anche REG145-148
    expect(counts[CompendiumCategory.classes], 12);
    expect(counts[CompendiumCategory.species], 9);
    expect(counts[CompendiumCategory.feats], 17);
    expect(counts[CompendiumCategory.backgrounds], 4);
    expect(counts[CompendiumCategory.glossary], 154); // 30/12/2026: GLO042 e GLO135
    expect(counts[CompendiumCategory.monsters], 102); // CRE001-102 (v0.114, 29/12/2026)
    const full = {
      CompendiumCategory.monsters,
      CompendiumCategory.glossary,
      CompendiumCategory.spells,
      CompendiumCategory.conditions,
      CompendiumCategory.items,
      CompendiumCategory.rules,
      CompendiumCategory.feats,
      CompendiumCategory.backgrounds,
      CompendiumCategory.species,
      CompendiumCategory.classes,
    };
    for (final c in CompendiumCategory.values) {
      if (!full.contains(c)) expect(counts[c], 0, reason: c.name);
    }
  });

  test('voci private: le approvate si contano (membri del gruppo), le bozze no', () {
    int spells(EntryStatus s) => countByCategory(
      CompendiumData([..._realPacks(), _private(s)]).visible(includeDrafts: false),
    )[CompendiumCategory.spells]!;
    expect(spells(EntryStatus.approvata), 340);
    expect(spells(EntryStatus.bozza), 339);
  });

  testWidgets('riquadri: 339, 15, 216, 227, 17, 4, 9 e 12 scritti, "In arrivo" solo sulla categoria vuota', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(412, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final data = CompendiumData(_realPacks());
    await t.pumpWidget(
      ProviderScope(
        overrides: [compendiumProvider.overrideWith((ref) async => data)],
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CompendiumHomePage(),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('339'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('216'), findsOneWidget);
    expect(find.text('227'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('154'), findsOneWidget);
    expect(find.text('102'), findsOneWidget);
    expect(find.text('In arrivo'), findsNWidgets(CompendiumCategory.values.where((c) => !c.hiddenWhenEmpty).length - 10));
  });
}
