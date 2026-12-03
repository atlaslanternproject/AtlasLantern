// Testo grande (130%, il massimo di Aspetto) su telefono piccolo e computer:
// le pagine principali non devono "sbordare" (Flutter segnala un errore se un
// elemento non ci sta, e il test fallisce). Uniformità, sotto-passo 4.
// Se fallisce: la pagina indicata ha un testo o una riga che non va a capo.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/pages/auth_page.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/pages/create_username_page.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/pages/register_page.dart';
import 'package:atlaslantern_flutter/features/home/presentation/pages/home_page.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final pages = <String, Widget>{
    'accesso': const AuthPage(),
    'registrazione': const RegisterPage(),
    'crea username': const CreateUsernamePage(),
    'impostazioni': const SettingsPage(),
    'home': const HomePage(),
  };
  for (final (device, size) in [
    ('telefono piccolo', const Size(360, 740)),
    ('computer', const Size(1440, 900)),
  ]) {
    for (final entry in pages.entries) {
      testWidgets('${entry.key} su $device con testo al 130%', (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
            theme: appTheme,
            locale: const Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: entry.value,
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
