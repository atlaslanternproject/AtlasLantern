// Registrazione (08/12/2026): una password con simboli (!, ?, @, spazi) non dà MAI
// l'errore dell'username; ogni errore compare sotto il suo campo.
// Valori finti: nessuna password vera nei test.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/auth/domain/register_form_check.dart';
import 'package:atlaslantern_flutter/features/auth/presentation/widgets/register_card.dart';
import 'package:atlaslantern_flutter/features/profile/domain/username_rules.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fakePasswords = ['Prova!123', 'a?b@c d!', '¡ñ€ 漢字 !!', '   !   '];

void main() {
  test('password con simboli e username valido: nessun problema', () {
    for (final pw in _fakePasswords) {
      expect(checkRegisterForm(username: 'mago_42', email: 'x@y.it', password: pw, confirm: pw), isEmpty,
          reason: pw);
    }
  });

  test('ogni problema è del suo campo', () {
    final p = checkRegisterForm(username: 'mago!', email: '', password: 'Prova!1', confirm: 'Prova!2');
    expect(p.keys.toSet(), {RegisterField.username, RegisterField.email, RegisterField.confirm});
    expect((p[RegisterField.username] as RegisterUsername).error, UsernameError.invalidCharacters);
    expect(p[RegisterField.confirm], isA<RegisterMismatch>());
  });

  testWidgets('nel modulo: password con "!" → nessun errore sotto l\'username', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(800, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SingleChildScrollView(child: RegisterCard())),
      ),
    ));
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    await t.enterText(find.byKey(const ValueKey('register-username')), 'mago_42');
    await t.enterText(find.byKey(const ValueKey('register-email')), 'finto@esempio.it');
    await t.enterText(find.byKey(const ValueKey('register-password')), 'Finta!?@ 1');
    await t.enterText(find.byKey(const ValueKey('register-confirm')), 'Finta!?@ 1');
    await t.tap(find.text(l10n.authSignUp));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text(l10n.usernameInvalidChars), findsNothing);
    expect(find.text(l10n.authErrorFieldEmpty), findsNothing);
    expect(find.text(l10n.authErrorPasswordsMismatch), findsNothing);

    // Username sbagliato: l'errore è sotto l'username (nel campo), non in fondo.
    await t.enterText(find.byKey(const ValueKey('register-username')), 'mago!');
    await t.tap(find.text(l10n.authSignUp));
    await t.pump();
    expect(find.descendant(of: find.byKey(const ValueKey('register-username')), matching: find.text(l10n.usernameInvalidChars)),
        findsOneWidget);
  });
}
