// Sotto-passo 7 (S13): le voci in attesa di ok restano spente, e l'eliminazione
// dell'account chiede sempre una conferma finale.
// Se il primo test fallisce: qualcuno ha acceso un interruttore in
// lib/core/config/feature_flags.dart → farlo SOLO dopo l'ok del proprietario
// (e con le regole pubblicate), poi aggiornare questo test.
import 'package:atlaslantern_flutter/core/config/feature_flags.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/widgets/account/delete_account_section.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('interruttori: informativa e S13 accesi, ritratto in attesa di Storage (02/12/2026)', () {
    expect(FeatureFlags.privacyPolicyApproved, isTrue);
    expect(FeatureFlags.accountRulesPublished, isTrue);
    expect(FeatureFlags.profilePhotoEnabled, isFalse);
  });

  testWidgets('Elimina account: conferma finale, Annulla non elimina nulla',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: DeleteAccountSection(hasPassword: true)),
      ),
    ));
    await tester.tap(find.text('Elimina il mio account per sempre'));
    await tester.pumpAndSettle();
    expect(find.text('Lasciare il regno per sempre?'), findsOneWidget);

    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    // Nessun errore mostrato: non è partita nessuna chiamata a Firebase.
    expect(find.text('Lasciare il regno per sempre?'), findsNothing);
    expect(find.textContaining('Impossibile'), findsNothing);
  });
}
