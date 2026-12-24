// Cornice comune con la navigazione (app/main_shell.dart), decisione del 03/12/2026:
// - tablet e computer: barra laterale SEMPRE visibile, anche nelle sottopagine,
//   con "Impostazioni" evidenziata;
// - telefono: barra in basso SEMPRE, anche nelle sottopagine e nelle pagine aperte sopra
//   (decisione del 24/12/2026; prima solo sulla pagina principale);
// - scelta "Barra in basso" su computer: come il telefono.
// Se fallisce: controllare AtlasNavigation (preferSideBar) e MainShell (onTap, shellNavigatorKey).
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/app/main_shell.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_bottom_bar.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_side_bar.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Widget _app(AppearanceSettings appearance) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) =>
            MainShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => Scaffold(
              body: TextButton(
                onPressed: () => context.push(AppRoutes.accountSettings),
                child: const Text('apri'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.accountSettings,
            builder: (context, state) => Scaffold(
              body: TextButton(
                // Pagina aperta sopra senza router (come la carta del compendio o i dadi).
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('sopra'))),
                ),
                child: const Text('sottopagina'),
              ),
            ),
          ),
        ],
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      initialAppearanceProvider.overrideWithValue(appearance),
      isGuestProvider.overrideWithValue(false), // accesso fatto (ospiti: guest_library_test.dart)
    ],
    child: MaterialApp.router(
      theme: appTheme,
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

Future<void> _openSubpage(WidgetTester tester) async {
  await tester.tap(find.text('apri'));
  await tester.pumpAndSettle();
  expect(find.text('sottopagina'), findsOneWidget);
}

void _size(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('computer: barra laterale anche nella sottopagina', (tester) async {
    _size(tester, 1440);
    await tester.pumpWidget(_app(const AppearanceSettings()));
    await tester.pumpAndSettle();
    expect(find.byType(AtlasSideBar), findsOneWidget);
    await _openSubpage(tester);
    expect(find.byType(AtlasSideBar), findsOneWidget);
    expect(find.byType(AtlasBottomBar), findsNothing);
    // Nella sottopagina delle impostazioni è evidenziata "Impostazioni".
    final selected = tester.widget<Semantics>(find.ancestor(
      of: find.text('Torre'),
      matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
    ).first);
    expect(selected.properties.selected, isTrue);
  });

  testWidgets('telefono: barra in basso sempre, anche nelle sottopagine e nelle pagine sopra', (tester) async {
    _size(tester, 390);
    await tester.pumpWidget(_app(const AppearanceSettings()));
    await tester.pumpAndSettle();
    expect(find.byType(AtlasBottomBar), findsOneWidget);
    await _openSubpage(tester);
    expect(find.byType(AtlasBottomBar), findsOneWidget);
    expect(find.byType(AtlasSideBar), findsNothing);
    // Nella sottopagina delle impostazioni è evidenziata "Torre".
    final selected = tester.widget<Semantics>(find.ancestor(
      of: find.text('Torre'),
      matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null),
    ).first);
    expect(selected.properties.selected, isTrue);
    // Pagina aperta sopra: la barra resta e la pagina finisce sopra la barra.
    await tester.tap(find.text('sottopagina'));
    await tester.pumpAndSettle();
    expect(find.text('sopra'), findsOneWidget);
    expect(find.byType(AtlasBottomBar), findsOneWidget);
    expect(tester.getRect(find.byType(AtlasBottomBar)).top, greaterThanOrEqualTo(tester.getBottomLeft(find.text('sopra')).dy));
    // Toccare una voce chiude la pagina sopra e torna alla pagina principale.
    await tester.tap(find.text('Mappa'));
    await tester.pumpAndSettle();
    expect(find.text('sopra'), findsNothing);
    expect(find.text('apri'), findsOneWidget);
  });

  testWidgets('telefono: il tasto Indietro funziona come prima', (tester) async {
    _size(tester, 390);
    await tester.pumpWidget(_app(const AppearanceSettings()));
    await tester.pumpAndSettle();
    await _openSubpage(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('apri'), findsOneWidget);
    expect(find.byType(AtlasBottomBar), findsOneWidget);
  });

  testWidgets('computer con "Barra in basso": come il telefono', (tester) async {
    _size(tester, 1440);
    await tester.pumpWidget(_app(
      const AppearanceSettings(navigation: AppearanceSettings.navigationBottom),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(AtlasSideBar), findsNothing);
    expect(find.byType(AtlasBottomBar), findsOneWidget);
  });

  testWidgets('dalla sottopagina, una voce riporta alla pagina principale', (tester) async {
    _size(tester, 1440);
    await tester.pumpWidget(_app(const AppearanceSettings()));
    await tester.pumpAndSettle();
    await _openSubpage(tester);
    await tester.tap(find.text('Mappa'));
    await tester.pumpAndSettle();
    expect(find.text('apri'), findsOneWidget);
  });

  test('la scelta della navigazione si salva e si rilegge', () {
    const a = AppearanceSettings(navigation: AppearanceSettings.navigationBottom);
    expect(AppearanceSettings.fromMap(a.toMap()), a);
    expect(AppearanceSettings.fromMap({'navigation': 'boh'}).navigation,
        AppearanceSettings.navigationSide);
  });
}
