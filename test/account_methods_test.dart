// Impostazioni > Account (03/12/2026): metodi di accesso (mai togliere l'ultimo),
// messaggi d'errore (metodo già di un altro profilo), controllo della nuova email,
// formato unico delle date e riga del metodo con il pulsante giusto.
import 'package:atlaslantern_flutter/core/format/atlas_formats.dart';
import 'package:atlaslantern_flutter/features/settings/domain/account_access.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/widgets/account/sign_in_method_row.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpRow(WidgetTester tester, SignInMethodRow row) =>
    tester.pumpWidget(MaterialApp(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: row),
    ));

void main() {
  test('non si toglie l\'ultimo metodo', () {
    expect(canRemoveMethod(['password']), isFalse);
    expect(canRemoveMethod(['password', 'google.com']), isTrue);
  });

  test('metodo già di un altro profilo → messaggio dedicato', () {
    for (final code in [
      'credential-already-in-use',
      'email-already-in-use',
      'account-exists-with-different-credential',
    ]) {
      expect(accountMethodErrorFromCode(code), AccountMethodError.otherProfile, reason: code);
    }
    expect(accountMethodErrorFromCode('invalid-credential'), AccountMethodError.wrongPassword);
    expect(accountMethodErrorFromCode('boh'), AccountMethodError.other);
  });

  test('nuova email: valida e diversa dall\'attuale', () {
    expect(checkNewEmail('non-una-email', 'a@b.it'), AccountMethodError.invalidEmail);
    expect(checkNewEmail(' A@B.it ', 'a@b.it'), AccountMethodError.sameEmail);
    expect(checkNewEmail('nuova@b.it', 'a@b.it'), isNull);
  });

  test('date nel formato scelto (gg/mm/aaaa predefinito)', () {
    final d = DateTime(2026, 12, 3, 18, 30);
    expect(formatDate(d), '03/12/2026');
    expect(formatDate(d, format: dateFormatMdy), '12/03/2026');
    expect(formatDate(d, format: dateFormatIso), '2026-12-03');
    expect(formatDateTime(d), '03/12/2026 18:30');
  });

  testWidgets('riga del metodo: Rimuovi spento se è l\'ultimo', (tester) async {
    await _pumpRow(tester, const SignInMethodRow(
        icon: Icons.mail_outline, name: 'Email e password', linked: true, canRemove: false));
    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(find.text('Rimuovi'), findsOneWidget);
    expect(button.onPressed, isNull);
    expect(tester.getSize(find.byType(TextButton)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('riga del metodo: Aggiungi se non collegato, In arrivo per Discord',
      (tester) async {
    var added = false;
    await _pumpRow(tester, SignInMethodRow(
        icon: Icons.g_mobiledata, name: 'Google', linked: false, canRemove: true,
        onAdd: () => added = true));
    await tester.tap(find.text('Aggiungi'));
    expect(added, isTrue);

    await _pumpRow(tester, const SignInMethodRow(
        icon: Icons.forum_outlined, name: 'Discord', linked: false, canRemove: false,
        comingSoon: true));
    await tester.tap(find.text('In arrivo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Discord arriverà'), findsOneWidget);
  });
}
