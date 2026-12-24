// Specie in Biblioteca e Revisione (24/12/2026): approvate dal proprietario il 24/12/2026, le
// vedono tutti (ospiti compresi, anche senza rete: sono nel pacchetto dell'app); la scheda
// mostra tipo di creatura, taglia (anche a scelta), velocità, tratti con il livello, usi e scelte
// interne, con i nomi delle voci collegate; 320 px, tema scuro e chiaro, senza errori.
// Se fallisce: presentation/species_facts.dart o i dati in tool/compendium/source/species/.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_browse.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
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

void main() {
  late AppLocalizations l;
  setUpAll(() async => l = await AppLocalizations.delegate.load(const Locale('it')));

  test('approvate il 24/12/2026: utenti e ospiti vedono le 9 specie', () {
    final data = _data();
    expect(countByCategory(data.visible(includeDrafts: false))[CompendiumCategory.species], 9);
    expect(data.guestVisible.where((e) => e.type == 'species').length, 9);
    expect(countByCategory(data.visible(includeDrafts: true))[CompendiumCategory.species], 9);
    expect(countByCategory(data.visible(includeDrafts: false))[CompendiumCategory.spells], 339);
  });

  for (final light in [false, true]) {
    testWidgets('Elfo e Umano a 320 px, tema ${light ? 'chiaro' : 'scuro'}: dati in parole, senza errori', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(320, 2400);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final data = _data();
      Future<void> show(String id) async {
        await t.pumpWidget(ProviderScope(
          overrides: [
            compendiumProvider.overrideWith((ref) async => data),
            preferencesUidProvider.overrideWithValue(null),
          ],
          child: MaterialApp(
            theme: buildAppTheme(light: light),
            locale: const Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[id]!, nameOf: entryNamesIn(data.byId.values, 'it')))),
          ),
        ));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: id);
      }

      await show('SPC003');
      expect(find.textContaining('Umanoide'), findsOneWidget);
      expect(find.textContaining(l.speciesTraitName('elvenLineage')), findsWidgets);
      expect(find.textContaining("Luci danzanti"), findsWidgets);
      expect(find.textContaining(l.compSpeciesSkillChoice('Intuizione, Percezione, Sopravvivenza')), findsOneWidget);
      expect(find.textContaining('${l.speciesTraitName('trance')}: ${l.compSpeciesSeeText}'), findsOneWidget);
      expect(find.textContaining('${l.speciesTraitName('darkvision')}: '), findsOneWidget, reason: 'una riga sola');
      await show('SPC010');
      expect(find.textContaining(l.compSpeciesSizeChoice('Media o Piccola')), findsOneWidget);
      expect(find.textContaining('Abile'), findsWidgets);
      await show('SPC002');
      expect(find.textContaining(l.compSpeciesFromLevel(5)), findsOneWidget);
      expect(find.textContaining(l.compSpeciesUsesPb), findsOneWidget);
    });
  }
}
