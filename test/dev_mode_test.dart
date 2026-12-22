// Modalità sviluppatore (03-04/12/2026): 6 tocchi sul logo non fanno nulla; al
// settimo, finché le funzioni del server non sono pubblicate, compare "in arrivo"
// e la modalità resta spenta (decide sempre il server, mai l'app).
import 'package:atlaslantern_flutter/core/config/feature_flags.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/widgets/information/dev_mode_tap.dart';
import 'package:atlaslantern_flutter/features/settings/provider/dev_mode_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('7 tocchi sul logo: "in arrivo" senza funzioni del server', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: DevModeTap(child: Text('LOGO'))),
      ),
    ));
    for (var i = 0; i < devModeTaps - 1; i++) {
      await tester.tap(find.text('LOGO'));
      await tester.pump();
    }
    expect(find.byType(Dialog), findsNothing);
    await tester.tap(find.text('LOGO'));
    await tester.pumpAndSettle();
    if (!FeatureFlags.serverFunctionsPublished) {
      expect(find.textContaining('controllo sul server'), findsOneWidget);
    }
    expect(container.read(devModeProvider).enabled, isFalse);
  });
}
