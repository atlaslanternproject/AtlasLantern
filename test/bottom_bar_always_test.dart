// Barra in basso SEMPRE sul telefono dopo l'accesso (24/12/2026, decisione del proprietario).
// Prove: niente coperto (ultima riga e pulsanti sopra la barra), schermo da 320 px con testo
// al 200% senza errori di spazio, tastiera aperta (il campo resta visibile), avviso
// "Modifica non salvata" anche uscendo dalla barra, accesso e registrazione fuori dalla
// cornice (senza barra). Ospiti: guest_library_test.dart. Voce evidenziata e Indietro:
// main_shell_test.dart. Se fallisce: app/main_shell.dart, router.dart, atlas_navigation.dart.
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/app/main_shell.dart';
import 'package:atlaslantern_flutter/app/router.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_bottom_bar.dart';
import 'package:atlaslantern_flutter/features/auth/access/access_rules.dart';
import 'package:atlaslantern_flutter/features/auth/providers/access_provider.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/features/characters/data/character_saver.dart';
import 'package:atlaslantern_flutter/features/characters/data/save_issue_store.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/save_issue.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'characters/character_helpers.dart';

/// Pagina lunga con l'ultima riga e un pulsante in fondo, e un campo di testo in basso.
Widget _page(String name) => Scaffold(
      body: Column(children: [
        Expanded(child: ListView(children: [for (var i = 0; i < 30; i++) Text('$name riga $i')])),
        const TextField(key: Key('campo')),
        FilledButton(onPressed: () {}, child: Text('$name pulsante')),
      ]),
    );

Widget _app({double text = 1, String start = AppRoutes.home, ProviderContainer? container}) {
  final router = GoRouter(initialLocation: start, routes: [
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      builder: (context, state, child) => MainShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => _page('casa')),
        GoRoute(path: AppRoutes.characters, builder: (_, _) => _page('taverna')),
      ],
    ),
  ]);
  final app = MaterialApp.router(
    theme: buildAppTheme(),
    locale: const Locale('it'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(text)), child: w!),
    routerConfig: router,
  );
  return container == null
      ? ProviderScope(overrides: [isGuestProvider.overrideWithValue(false)], child: app)
      : UncontrolledProviderScope(container: container, child: app);
}

void _size(WidgetTester t, double w, double h) {
  t.view.physicalSize = Size(w, h);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void _aboveBar(WidgetTester t, Finder f) {
  final bar = t.getRect(find.byType(AtlasBottomBar));
  expect(t.getRect(f).bottom, lessThanOrEqualTo(bar.top + 0.01), reason: 'coperto dalla barra');
}

void main() {
  testWidgets('niente coperto: pulsante e ultima riga sopra la barra', (t) async {
    _size(t, 390, 800);
    await t.pumpWidget(_app());
    await t.pumpAndSettle();
    _aboveBar(t, find.text('casa pulsante'));
    await t.drag(find.byType(ListView), const Offset(0, -3000));
    await t.pumpAndSettle();
    _aboveBar(t, find.text('casa riga 29'));
  });

  testWidgets('320 px con testo al 200%: barra senza errori di spazio', (t) async {
    _size(t, 320, 640);
    await t.pumpWidget(_app(text: 2));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.byType(AtlasBottomBar), findsOneWidget);
    _aboveBar(t, find.text('casa pulsante'));
  });

  testWidgets('tastiera aperta: il campo resta visibile sopra la tastiera', (t) async {
    _size(t, 390, 800);
    t.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(t.view.resetViewInsets);
    await t.pumpWidget(_app());
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(t.getRect(find.byKey(const Key('campo'))).bottom, lessThanOrEqualTo(800 - 320));
  });

  testWidgets('"Modifica non salvata" compare anche uscendo dalla barra', (t) async {
    SharedPreferences.setMockInitialValues({});
    _size(t, 390, 800);
    final before = hero();
    final issue = SaveIssue(
      characterId: 'c1',
      before: before,
      after: addFromCatalog(before, obj(torch), random: seeded()),
      reason: 'permission-denied',
      at: DateTime(2026),
    );
    final c = ProviderContainer(overrides: [
      isGuestProvider.overrideWithValue(false),
      characterSaverProvider.overrideWithValue(CharacterSaver(write: (_, _) async {}, report: (_) {})),
    ]);
    addTearDown(c.dispose);
    await t.runAsync(() => c.read(saveIssuesProvider.notifier).add(issue));
    await t.pumpWidget(_app(start: AppRoutes.characters, container: c));
    await t.pumpAndSettle();
    await t.tap(find.text('Mappa'));
    await t.pumpAndSettle();
    expect(find.textContaining('non è stata salvata online'), findsOneWidget);
    await t.tap(find.text('Lascia stare'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.text('casa pulsante'), findsOneWidget, reason: 'dopo la scelta si va alla voce toccata');
  });

  test('accesso e registrazione stanno fuori dalla cornice: niente barra', () {
    final c = ProviderContainer(overrides: [accessStatusProvider.overrideWithValue(AccessStatus.loading)]);
    addTearDown(c.dispose);
    final routes = c.read(routerProvider).configuration.routes;
    final top = [for (final r in routes) if (r is GoRoute) r.path];
    expect(top, containsAll([AppRoutes.login, AppRoutes.register, AppRoutes.verifyEmail, AppRoutes.loading]));
    final shell = routes.whereType<ShellRoute>().single;
    List<String> paths(List<RouteBase> rs) =>
        [for (final r in rs) ...[if (r is GoRoute) r.path, ...paths(r.routes)]];
    expect(paths(shell.routes), isNot(contains(AppRoutes.login)));
    expect(paths(shell.routes), contains(AppRoutes.home));
  });
}
