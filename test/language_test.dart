// Test della lingua: valori ammessi, salvataggio sul dispositivo, lettura
// all'avvio e pagina Impostazioni > Lingua che cambia davvero i testi.
// Se fallisce: controllare lib/features/settings/provider/language_provider.dart
// e lib/features/settings/presentation/pages/language_settings_page.dart.
import 'package:atlaslantern_flutter/features/settings/data/local_settings_storage.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/language_settings_page.dart';
import 'package:atlaslantern_flutter/features/settings/provider/language_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('localeFromCode: solo it/en, altrimenti italiano', () {
    expect(localeFromCode('en'), const Locale('en'));
    expect(localeFromCode('it'), const Locale('it'));
    expect(localeFromCode(null), const Locale('it'));
    expect(localeFromCode('fr'), const Locale('it'));
  });

  test('la scelta si salva e si rilegge all\'avvio', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(languageProvider), const Locale('it'));
    await container.read(languageProvider.notifier).setLanguage('en');
    expect(container.read(languageProvider), const Locale('en'));
    expect(await loadSavedLanguage(LocalSettingsStorage()), const Locale('en'));
  });

  testWidgets('la pagina Lingua cambia i testi dell\'app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            locale: ref.watch(languageProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LanguageSettingsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lingua'), findsOneWidget);
    expect(find.text('Conferma'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.tap(find.text('Conferma'));
    await tester.pumpAndSettle();

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(languageStorageKey), 'en');
  });
}
