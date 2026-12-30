// Revisione dei dati di tiro (24/12/2026): filtro per lotto e, nella scheda di una voce SAZ,
// i dati in parole con accanto il testo dell'incantesimo (approvato, invariato).
// Se fallisce: review/review_logic.dart, review/review_entry_page.dart, spell/spell_action_facts.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/shipped_reviews.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/review/review_entry_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/review/review_logic.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/provider/dev_mode_provider.dart';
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
  final all = data.byId.values.toList();

  test('lotti: campione 1, poi 2 e 3 da circa 30; il filtro tiene solo il lotto scelto', () {
    // 29/12/2026 (Parte 6): lotto 4 = 91 dati nuovi (SAZ081-171).
    expect(spellActionBatches(all), [1, 2, 3, 4]);
    int n(int b) => all.where((e) => matchesBatch(e, {b})).length;
    expect([n(1), n(2), n(3), n(4)], [10, 35, 35, 91]);
    expect(all.where((e) => matchesBatch(e, const {})).length, all.length, reason: 'nessun lotto scelto = tutto');
    expect(all.where((e) => e.type == 'spell' && matchesBatch(e, {1})), isEmpty);
    expect(all.where((e) => e.type == 'spell_action' && matchesBatch(e, {1, 2, 3})).every((e) => e.isApproved), isTrue, reason: 'approvati il 24/12/2026');
    // Lotto 4: i 17 rimasti da approvare (DA-CONFERMARE 57) approvati il 30/12/2026.
    expect(all.where((e) => e.type == 'spell_action' && matchesBatch(e, {4}) && !e.isApproved).length, 0);
  });

  testWidgets('scheda di revisione SAZ: dati in parole + testo dell\'incantesimo', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(412, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(overrides: [
      compendiumProvider.overrideWith((ref) async => data),
      shippedReviewsProvider.overrideWith((ref) async => const {}),
      preferencesUidProvider.overrideWithValue('u1'),
    ]);
    addTearDown(c.dispose);
    c.read(devModeProvider.notifier).enable();
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ReviewEntryPage(id: 'SAZ005'),
      ),
    ));
    await t.pumpAndSettle();
    final l = await AppLocalizations.delegate.load(const Locale('it'));
    expect(find.text(l.spellFactsTitle), findsOneWidget);
    expect(find.text(l.spellFactBatch(1)), findsOneWidget);
    expect(find.textContaining('8d6 Fuoco'), findsOneWidget);
    expect(find.text(l.spellFactSpellText), findsOneWidget);
    expect(find.textContaining(data.byId['SPL162']!.text['it']!.substring(0, 30)), findsOneWidget);
    expect(find.byKey(const Key('spell-roll-damage')), findsOneWidget);
  });
}
