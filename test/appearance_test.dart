// Test di Aspetto: valori ammessi, salvataggio/lettura all'avvio, e la pagina
// che cambia davvero carattere (Lexend) e dimensione del testo dell'app.
// Se fallisce: domain/appearance_settings.dart, provider/appearance_provider.dart,
// pages/appearance_settings_page.dart,
// pages/accessibility_settings_page.dart, app/app.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/data/local_settings_storage.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/accessibility_settings_page.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('valori non validi → predefiniti', () {
    final a = AppearanceSettings.fromMap(
        {'textScale': 999, 'dyslexiaFont': 'sì', 'themeMode': 'viola'});
    expect(a, const AppearanceSettings());
    expect(AppearanceSettings.fromMap(null), const AppearanceSettings());
    expect(
      AppearanceSettings.fromMap(
          {'textScale': 120, 'dyslexiaFont': true, 'themeMode': 'light'}),
      const AppearanceSettings(
          textScale: 120, dyslexiaFont: true, themeMode: 'light'),
    );
  });

  test('si salva e si rilegge all\'avvio', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(appearanceProvider.notifier).update(
        const AppearanceSettings(textScale: 130, dyslexiaFont: true));
    final saved = await loadSavedAppearance(LocalSettingsStorage());
    expect(saved.textScale, 130);
    expect(saved.dyslexiaFont, isTrue);
  });

  testWidgets('la pagina cambia carattere e dimensione del testo',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late double scale;
    late String? font;
    await tester.pumpWidget(ProviderScope(
      child: Consumer(builder: (context, ref, _) {
        final a = ref.watch(appearanceProvider);
        return MaterialApp(
          theme: buildAppTheme(fontFamily: a.dyslexiaFont ? 'Lexend' : null),
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(a.textScale / 100)),
            child: child!,
          ),
          home: Builder(builder: (context) {
            scale = MediaQuery.textScalerOf(context).scale(10) / 10;
            font = Theme.of(context).textTheme.bodyMedium?.fontFamily;
            // Lexend è in Accessibilità, la dimensione del testo in Aspetto.
            return Column(children: const [
              Expanded(child: AccessibilitySettingsPage()),
              Expanded(child: AppearanceSettingsPage()),
            ]);
          }),
        );
      }),
    ));
    await tester.pumpAndSettle();
    expect(scale, 1.0);
    expect(font, isNot('Lexend'));

    // 04/12/2026: le scelte cambiano solo l'anteprima; l'app cambia con Conferma.
    // Primo interruttore = Lexend (Accessibilità, in alto).
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(font, isNot('Lexend'));
    await tester.tap(find.text('Conferma').first);
    await tester.pumpAndSettle();
    expect(font, 'Lexend');

    await tester.tap(find.text('Dimensione del testo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('130 %').last);
    await tester.pumpAndSettle();
    expect(scale, 1.0);
    // Annulla: la bozza torna com'era, l'app non cambia.
    await tester.tap(find.text('Annulla').last);
    await tester.pumpAndSettle();
    expect(scale, 1.0);
    await tester.tap(find.text('130 %').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conferma').last);
    await tester.pumpAndSettle();
    expect(scale, closeTo(1.3, 0.001));
  });
}
