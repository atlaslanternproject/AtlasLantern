// Test della Revisione compendio: stato effettivo, filtri, "prossima voce",
// revisioni salvate ed esportate nel formato di reviews.json, unione nello script,
// scheda con il testo italiano dell'SRD 5.2.1 e pulsante Approva.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/review_store.dart';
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
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../tool/compendium/pack_builder.dart';

Future<String> _asset(String path) async => File(path).readAsString();

void main() {
  late CompendiumData data;
  setUpAll(() async {
    data = await CompendiumRepository(loadAsset: _asset, store: MemoryPackStore()).load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('filtri e prossima voce da rivedere', () {
    // Dal 09/12/2026 le voci SRD sono approvate: la revisione si prova su una copia in bozza.
    final all = sortedEntries(data.byId.values.map((e) => e.copyWith(status: EntryStatus.bozza)));
    final a = all[0].id, b = all[1].id, c = all[2].id;
    final local = {
      a: EntryReview(status: reviewApproved, at: DateTime(2026, 12, 8)),
      b: EntryReview(status: reviewToFix, note: 'nome', at: DateTime(2026, 12, 8)),
    };
    expect(effectiveStatus(all[0], local), reviewApproved);
    expect(effectiveStatus(all[2], local), isNull);
    expect(all.where((e) => matchesFilter(e, local, ReviewFilter.toFix)).single.id, b);
    expect(all.where((e) => matchesFilter(e, local, ReviewFilter.toReview)).length, all.length - 2);
    expect(nextToReview(all, local, a), c);
    expect(nextToReview(all, local, all.last.id), all.firstWhere((e) => !local.containsKey(e.id)).id);
  });

  test('revisioni salvate, esportate e unite dallo script', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final r = c.read(compendiumReviewsProvider.notifier);
    await r.set('SPL162', reviewApproved, now: DateTime(2026, 12, 8));
    await r.set('CAN002', reviewToFix, note: 'manca il nome', now: DateTime(2026, 12, 8));
    final exported = jsonDecode(r.exportJson()) as Map;
    expect((exported['reviews'] as Map).keys, ['CAN002', 'SPL162']);
    final dir = Directory.systemTemp.createTempSync('reviews');
    final incoming = File('${dir.path}/in.json')..writeAsStringSync(r.exportJson());
    final target = File('${dir.path}/reviews.json')..writeAsStringSync('{"reviews": {"CAN001": {"status": "approvata"}}}');
    expect(mergeReviews(incoming, target), 2);
    expect(readReviews(target), {'CAN001': 'approvata', 'CAN002': 'da_correggere', 'SPL162': 'approvata'});
    dir.deleteSync(recursive: true);
  });

  testWidgets("scheda: testo italiano dell'SRD 5.2.1, Approva salva", (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // La Revisione si apre solo con un account (modalità sviluppatore): dal 24/12/2026 i dati di
    // tiro sono approvati e la scheda di Palla di fuoco mostra "Tira dalla carta", che legge l'account.
    final c = ProviderContainer(overrides: [compendiumProvider.overrideWith((ref) async => data), preferencesUidProvider.overrideWithValue('u1')]);
    addTearDown(c.dispose);
    c.read(devModeProvider.notifier).enable();
    await c.read(compendiumProvider.future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: AppRoutes.compendiumReviewEntry('SPL162'),
          routes: [
            GoRoute(
              path: '${AppRoutes.compendiumReview}/:id',
              builder: (context, state) => ReviewEntryPage(id: state.pathParameters['id']!),
            ),
          ],
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Palla di fuoco'), findsWidgets);
    expect(find.textContaining('Testo italiano in arrivo'), findsNothing);
    expect(find.textContaining('Una scia di luce brillante', findRichText: true), findsOneWidget);
    expect(find.textContaining('Invocazione', findRichText: true), findsOneWidget); // scuola tradotta
    expect(find.textContaining('45 m', findRichText: true), findsOneWidget); // 150 ft in metri
    await tester.ensureVisible(find.text('Approva'));
    await tester.tap(find.text('Approva'));
    await tester.pump();
    expect(c.read(compendiumReviewsProvider)['SPL162']?.status, reviewApproved);
    await tester.pumpAndSettle();
    // "Una voce alla volta" (prossima bozza) è provato sopra con nextToReview: dal 23/12/2026
    // (equipaggiamento approvato) nei pacchetti veri non ci sono più bozze da aprire.
  });
}
