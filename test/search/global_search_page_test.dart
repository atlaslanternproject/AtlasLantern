// RICERCA OVUNQUE (mockup 28/12/2026) — la pagina: risultati per gruppo, "Anche nel testo" con
// la parola evidenziata, "Solo Warlock" dai filtri, ricerche recenti salvate solo sul dispositivo
// e cancellabili; telefono da 320 px con testo al 200% e computer con i filtri a destra.
// Se fallisce: features/search/presentation/global_search_page.dart e i file accanto.
import 'dart:io';

import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/home/presentation/home_header.dart';
import 'package:atlaslantern_flutter/features/profile/providers/profile_photo_provider.dart';
import 'package:atlaslantern_flutter/features/search/data/recent_searches.dart';
import 'package:atlaslantern_flutter/features/search/presentation/global_search_page.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/features/settings/provider/account_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

late CompendiumData _data;

Future<void> _pump(WidgetTester t, {Size size = const Size(412, 900), double text = 1, Brightness light = Brightness.dark}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      preferencesUidProvider.overrideWithValue('u1'),
      compendiumProvider.overrideWith((ref) async => _data),
    ],
    child: MaterialApp(
      theme: buildAppTheme(light: light == Brightness.light),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(disableAnimations: true, textScaler: TextScaler.linear(text)),
        child: w!,
      ),
      home: const GlobalSearchPage(),
    ),
  ));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    _data = await CompendiumRepository(
      loadAsset: (p) async => File(p).readAsStringSync(),
      store: MemoryPackStore(),
      includePrivate: false,
    ).load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('frase trovata dentro una supplica del Warlock', (t) async {
    await _pump(t);
    await t.tap(find.text('Anche nel testo'));
    await t.enterText(find.byKey(const Key('global-search-field')), 'oscurità');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('search-more-filters')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('search-class-warlock')));
    await t.tap(find.byKey(const Key('search-class-warlock')));
    await t.pumpAndSettle();
    expect(find.text('Solo Warlock'), findsOneWidget);
    expect(find.text('Cerca solo in'), findsNothing, reason: 'sul telefono il pannello si chiude da solo');
    expect(find.text('Vista del diavolo', skipOffstage: false), findsOneWidget);
    expect(find.text('Supplica · Warlock', skipOffstage: false), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('ricerche recenti: solo sul dispositivo, si cancellano', (t) async {
    await _pump(t);
    final field = find.byKey(const Key('global-search-field'));
    await t.enterText(field, 'riposo breve');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getStringList(recentSearchKey), ['riposo breve']);
    await t.enterText(field, '');
    await t.pumpAndSettle();
    expect(find.text('Ricerche recenti'), findsOneWidget);
    await t.tap(find.byKey(const Key('search-recent-riposo breve')));
    await t.pumpAndSettle();
    expect(find.text('Ricerche recenti'), findsNothing);
    await t.enterText(field, '');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('search-recent-clear')));
    await t.pumpAndSettle();
    expect(find.text('Ricerche recenti'), findsNothing);
    expect((await SharedPreferences.getInstance()).getStringList(recentSearchKey), isNull);
  });

  testWidgets('Mappa: lente accanto alla campanella (48 px, nessun numero), apre la ricerca', (t) async {
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: HomeHeader())),
      GoRoute(path: AppRoutes.search, builder: (_, _) => const Scaffold(body: Text('RICERCA'))),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(ProviderScope(
      overrides: [
        usernameProvider.overrideWith((ref) async => 'yato'),
        profilePhotoUrlProvider.overrideWith((ref) async => null),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await t.pumpAndSettle();
    final lens = find.byKey(const Key('home-search'));
    expect(t.getSize(lens).shortestSide, greaterThanOrEqualTo(48));
    expect(t.getRect(lens).right, lessThan(t.getRect(find.byKey(const Key('home-dm-notices'))).left));
    expect(find.byType(Badge), findsNothing);
    await t.tap(lens);
    await t.pumpAndSettle();
    expect(find.text('RICERCA'), findsOneWidget);
  });

  for (final light in Brightness.values) {
    testWidgets('telefono da 320 px con testo al 200% e computer, tema ${light.name}: niente fuori schermo', (t) async {
      await _pump(t, size: const Size(320, 700), text: 2, light: light);
      await t.enterText(find.byKey(const Key('global-search-field')), 'oscurità');
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Anche nel testo'));
      await t.tap(find.text('Anche nel testo'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const Key('search-more-filters')));
      await t.tap(find.byKey(const Key('search-more-filters')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await _pump(t, size: const Size(1440, 900), light: light);
      expect(find.text('Cerca solo in'), findsOneWidget); // filtri sempre a destra
      await t.enterText(find.byKey(const Key('global-search-field')), 'fireball');
      await t.pumpAndSettle();
      expect(find.text('Palla di fuoco'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
