// Vibrazione e Suoni (Notifiche, 04/12/2026): tipi accesi/spenti, salvataggio,
// vecchia scelta di Gameplay ripresa una volta, suoni spenti di base, pagina.
// Se fallisce: feedback_settings.dart, feedback_provider.dart, feedback_settings_page.dart.
import 'dart:convert';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/local_settings_storage.dart';
import 'package:atlaslantern_flutter/features/settings/domain/feedback_settings.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/feedback_settings_page.dart';
import 'package:atlaslantern_flutter/features/settings/provider/feedback_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('predefiniti: vibrazione accesa, suoni spenti; i tipi seguono il generale', () {
    const f = FeedbackSettings();
    expect(f.vibrates(FeedbackSettings.typeCritical), isTrue);
    expect(f.plays(FeedbackSettings.typeCritical), isFalse);
    final off = f.toggleType(FeedbackSettings.typeTap, on: false);
    expect(off.vibrates(FeedbackSettings.typeTap), isFalse);
    expect(off.vibrates(FeedbackSettings.typeFumble), isTrue);
    expect(off.copyWith(vibration: false).vibrates(FeedbackSettings.typeFumble), isFalse);
    expect(FeedbackSettings.fromMap(off.toMap()), off);
    expect(FeedbackSettings.fromMap({'vibration': 'x', 'soundsOff': 3}), f);
  });

  test('prima volta: riprende la vibrazione spenta in Gameplay e la salva', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.gameplay.v1': jsonEncode({'diceAnimation': 'fast2d', 'vibration': false}),
    });
    final f = await loadSavedFeedback(LocalSettingsStorage());
    expect(f.vibration, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(feedbackStorageKey), isNotNull);
  });

  testWidgets('pagina Vibrazione: generale spento = tipi non toccabili', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FeedbackSettingsPage(sound: false),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Critico'), findsOneWidget);
    expect(find.byTooltip('Prova: Critico'), findsOneWidget);
    await tester.tap(find.byType(Switch).first); // generale
    await tester.pumpAndSettle();
    expect(container.read(feedbackProvider).vibration, isFalse);
    final typeSwitch = tester.widget<Switch>(find.byType(Switch).at(1));
    expect(typeSwitch.onChanged, isNull);
  });
}
