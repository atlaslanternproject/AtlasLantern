// PREFERITI e CONFRONTO (29/12/2026, Parte 8): la pagina dei preferiti mostra le voci con la
// stella e gli aperti di recente; il confronto si sceglie dal pop-up (solo voci dello stesso
// tipo) e mostra una riga per dato con "—" dove manca; una voce che non c'è → frase chiara.
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_choices.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/favorites_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/compare/compare_page.dart';
import 'package:atlaslantern_flutter/compendium/presentation/compare/compare_picker.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_choices_providers.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'browse_test.dart' show all, fireball;

Future<void> _pump(WidgetTester t, GoRouter router,
    {Set<String> favorites = const {}, List<String> recent = const [], Size size = const Size(412, 900), double text = 1}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      isGuestProvider.overrideWithValue(false),
      initialCompendiumChoicesProvider.overrideWithValue(CompendiumChoices(favorites: favorites)),
      initialCompendiumHistoryProvider.overrideWithValue(CompendiumHistory(recent: recent)),
      compendiumProvider.overrideWith((ref) async => CompendiumData([
            CompendiumPack(pack: 'spells', source: EntrySource.srd52, version: 1, entries: all),
          ])),
    ],
    child: MaterialApp.router(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)), child: child!),
    ),
  ));
  await t.pumpAndSettle();
}

GoRouter _router(Widget home) => GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/compendium/compare',
        builder: (_, s) => ComparePage(a: s.uri.queryParameters['a']!, b: s.uri.queryParameters['b']!),
      ),
    ]);

void main() {
  testWidgets('Preferiti: le voci con la stella e, sotto, gli aperti di recente', (t) async {
    await _pump(t, _router(const FavoritesPage()), favorites: {'SPL162', 'SPL055'}, recent: ['SPL001']);
    expect(find.byKey(const ValueKey('favorites-SPL162')), findsOneWidget);
    expect(find.byKey(const ValueKey('favorites-SPL055')), findsOneWidget);
    expect(find.byKey(const ValueKey('recent-SPL001')), findsOneWidget);
    expect(find.text('Aperti di recente'), findsOneWidget);
  });

  testWidgets('Preferiti vuoti: la frase che spiega come aggiungerli', (t) async {
    await _pump(t, _router(const FavoritesPage()));
    expect(find.textContaining('Nessun preferito'), findsOneWidget);
  });

  testWidgets('Confronta: il pop-up elenca solo lo stesso tipo e apre la tabella', (t) async {
    await _pump(
        t,
        _router(Builder(
            builder: (c) => Scaffold(
                body: TextButton(onPressed: () => showComparePicker(c, fireball), child: const Text('apri'))))));
    await t.tap(find.text('apri'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('compare-pick-SPL162')), findsNothing); // non la voce stessa
    await t.enterText(find.byType(TextField), 'scudo');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('compare-pick-SPL055')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('compare-table')), findsOneWidget);
    expect(find.text('Palla di fuoco'), findsOneWidget);
    expect(find.text('Scudo'), findsOneWidget);
  });

  testWidgets('Confronto con una voce che non c\'è: frase chiara, niente errori', (t) async {
    final r = _router(const SizedBox());
    await _pump(t, r);
    r.go('/compendium/compare?a=SPL162&b=XXX999');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('compare-missing')), findsOneWidget);
  });

  testWidgets('320 px e testo al 200%: Preferiti e Confronto senza parti tagliate', (t) async {
    final r = _router(const FavoritesPage());
    await _pump(t, r, favorites: {'SPL162'}, recent: ['SPL055'], size: const Size(320, 900), text: 2);
    expect(t.takeException(), isNull);
    r.go('/compendium/compare?a=SPL162&b=SPL055');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('compare-table')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
