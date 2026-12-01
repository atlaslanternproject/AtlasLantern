// Test di Account (sotto-passo 6): metodi di accesso, controlli della nuova
// password, messaggi d'errore, modulo di cambio password.
// Se fallisce: domain/account_access.dart, widgets/account/change_password_form.dart.
import 'package:atlaslantern_flutter/features/settings/domain/account_access.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/widgets/account/change_password_form.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('metodi di accesso', () {
    expect(hasPasswordAccess(['password']), isTrue);
    expect(hasPasswordAccess(['google.com']), isFalse);
    expect(hasGoogleAccess(['password', 'google.com']), isTrue);
  });

  test('controlli della nuova password', () {
    expect(checkNewPassword('segreta1', 'segreta2'), PasswordChangeError.mismatch);
    expect(checkNewPassword('abc', 'abc'), PasswordChangeError.weak);
    expect(checkNewPassword('segreta1', 'segreta1'), isNull);
  });

  test('codici Firebase → messaggi', () {
    expect(passwordErrorFromCode('invalid-credential'),
        PasswordChangeError.wrongCurrent);
    expect(passwordErrorFromCode('wrong-password'),
        PasswordChangeError.wrongCurrent);
    expect(passwordErrorFromCode('too-many-requests'),
        PasswordChangeError.tooManyRequests);
    expect(passwordErrorFromCode('qualcosa'), PasswordChangeError.other);
  });

  testWidgets('modulo: password diverse → messaggio, senza chiamare Firebase',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChangePasswordForm(email: 'prova@test.it'),
          ),
        ),
      ),
    ));
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'vecchia1');
    await tester.enterText(fields.at(1), 'nuova123');
    await tester.enterText(fields.at(2), 'nuova999');
    await tester.tap(find.text('Cambia password'));
    await tester.pump();
    expect(find.text('Le due nuove password non coincidono.'), findsOneWidget);
  });
}
