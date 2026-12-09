// Lucien "serio" negli avvisi importanti (scelta del proprietario, 09/12/2026):
// conferma prima di cancellare (showAtlasConfirm con destructive) ed errori di
// salvataggio o connessione (AtlasErrorBox). Non negli altri pop-up e negli avvisi "info".
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/feedback/atlas_error_box.dart';
import 'package:atlaslantern_flutter/core/widgets/feedback/atlas_popup.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/atlas_mascot.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/lucien_mood.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => ProviderScope(child: MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ));

void main() {
  for (final destructive in [true, false]) {
    testWidgets('conferma ${destructive ? 'per cancellare: Lucien serio' : 'normale: niente Lucien'}', (t) async {
      await t.pumpWidget(_app(Builder(
        builder: (c) => TextButton(
          onPressed: () => showAtlasConfirm(c, title: 'T', message: 'M', confirmText: 'OK', destructive: destructive),
          child: const Text('apri'),
        ),
      )));
      await t.tap(find.text('apri'));
      await t.pump(const Duration(milliseconds: 400));
      final lucien = find.byKey(const Key('popup-lucien'));
      expect(lucien, destructive ? findsOneWidget : findsNothing);
      if (destructive) expect(t.widget<AtlasMascot>(lucien).mood, LucienMood.serio);
    });
  }

  testWidgets('riquadro di errore: Lucien con errori di rete o salvataggio, non con "info"', (t) async {
    Future<bool> shows(AtlasErrorBox box) async {
      await t.pumpWidget(_app(box));
      return find.byKey(const Key('error-lucien')).evaluate().isNotEmpty;
    }

    expect(await shows(const AtlasErrorBox(message: 'x', code: 'auth/network-request-failed')), isTrue);
    expect(await shows(const AtlasErrorBox(message: 'x', lucien: true)), isTrue);
    expect(await shows(const AtlasErrorBox(message: 'x', code: 'auth/invalid-credential')), isFalse);
    expect(await shows(const AtlasErrorBox(message: 'x', info: true, lucien: true)), isFalse);
  });
}
