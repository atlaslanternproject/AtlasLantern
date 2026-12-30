// Bug delle revisioni (segnalato dal proprietario, 09/12/2026): "approvavo gli
// incantesimi, ma riaprendo l'app o la scheda risultavano di nuovo da approvare".
// Ora (F3) la revisione parte da reviews.json nel pacchetto e il dispositivo aggiunge
// solo le decisioni nuove, contate come "da riportare". Qui si prova che:
// 1. approvo → riapro l'app → resta approvata (e "da riportare");
// 2. il browser perde i suoi dati → le decisioni già riportate restano;
// 3. "Da correggere" con nota da reviews.json; una decisione uguale non è da riportare;
// 4. la scheda di revisione unica filtra per tipo (regole REG, incantesimi…).
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/review_store.dart';
import 'package:atlaslantern_flutter/compendium/data/shipped_reviews.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/presentation/review/compendium_review_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/review/review_logic.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/provider/dev_mode_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../tool/compendium/pack_builder.dart';

Future<String> _asset(String path) async => File(path).readAsString();

Future<Map<String, EntryReview>> _open() async {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  c.read(compendiumReviewsProvider);
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return c.read(compendiumReviewsProvider);
}

void main() {
  late CompendiumData data;
  setUpAll(() async {
    data = await CompendiumRepository(loadAsset: _asset, store: MemoryPackStore()).load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  CompendiumEntry draft(String id) => data.byId[id]!.copyWith(status: EntryStatus.bozza);

  test('1. approvo, riapro l\'app: resta approvata e "da riportare"', () async {
    final c = ProviderContainer();
    await c.read(compendiumReviewsProvider.notifier).set('REG002', reviewApproved);
    c.dispose();
    final local = await _open();
    expect(effectiveStatus(draft('REG002'), local), reviewApproved);
    expect(pendingReportCount(local, const {}), 1);
  });

  test('2. dati del browser persi: le decisioni riportate in reviews.json restano', () async {
    final shipped = parseReviews('{"reviews": {"REG002": {"status": "approvata"}}}');
    final local = await _open(); // dispositivo vuoto
    expect(local, isEmpty);
    expect(effectiveStatus(draft('REG002'), local, shipped), reviewApproved);
    expect(matchesFilter(draft('REG002'), local, ReviewFilter.toReview, shipped), isFalse);
    expect(nextToReview([draft('REG001'), draft('REG002'), draft('REG003')], local, 'REG001', shipped), 'REG003');
  });

  test('3. "Da correggere" con nota da reviews.json; decisione uguale = niente da riportare', () {
    final shipped = parseReviews('{"reviews": {"AST001": {"status": "da_correggere", "note": "sigla"}}}');
    expect(matchesFilter(draft('AST001'), const {}, ReviewFilter.toFix, shipped), isTrue);
    expect(effectiveNote('AST001', const {}, shipped), 'sigla');
    final same = {'AST001': EntryReview(status: reviewToFix, note: 'sigla', at: DateTime(2026, 12, 9))};
    expect(isPendingReport('AST001', same, shipped), isFalse);
    final changed = {'AST001': EntryReview(status: reviewApproved, at: DateTime(2026, 12, 9))};
    expect(isPendingReport('AST001', changed, shipped), isTrue);
  });

  test('reviews.json dell\'app = quello dello script (354 approvate già riportate)', () {
    final text = File(shippedReviewsAsset).readAsStringSync();
    expect(text, shippedReviewsJson(File('tool/compendium/reviews.json')));
    expect(parseReviews(text).values.where((r) => r.status == reviewApproved).length, greaterThanOrEqualTo(354));
  });

  testWidgets('4. revisione unica: filtro Tipo = Regola mostra solo le REG', (tester) async {
    tester.view.physicalSize = const Size(1200, 30000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(overrides: [
      compendiumProvider.overrideWith((ref) async => data),
      shippedReviewsProvider.overrideWith((ref) async => const {}),
      // Accesso finto: i filtri degli incantesimi (Parte 8) leggono i dati di tiro, che lo chiedono.
      preferencesUidProvider.overrideWithValue('prova'),
    ]);
    addTearDown(c.dispose);
    c.read(devModeProvider.notifier).enable();
    await c.read(compendiumProvider.future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CompendiumReviewPage(),
      ),
    ));
    await tester.pumpAndSettle();
    // Le REG sono approvate (10/12/2026; REG038-050 il 23/12/2026; REG051-064 il 24/12/2026; REG065-067 il 26/12/2026; REG071-140 tranne 7 il 29/12/2026):
    // si guardano tra le Approvate.
    await tester.tap(find.text('Approvate'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('review-type-rule')));
    await tester.pumpAndSettle();
    expect(find.textContaining('REG001', findRichText: true), findsOneWidget);
    expect(find.textContaining('REG050', findRichText: true), findsOneWidget);
    expect(find.textContaining('AST001', findRichText: true), findsNothing);
    expect(find.textContaining('148 voci'), findsOneWidget); // + REG142-144 (29/12/2026, Parte 3); + le ultime 11 e REG145-148 (30/12/2026)
  });
}
