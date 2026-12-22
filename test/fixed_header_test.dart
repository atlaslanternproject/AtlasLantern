// Intestazione fissa (02/12/2026): scorrendo la lista, il titolo resta in alto.
// Se fallisce: lib/core/widgets/layout/atlas_fixed_header_page.dart.
import 'package:atlaslantern_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Impostazioni: il titolo resta fisso quando si scorre',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 500); // finestra piccola: si scorre
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
    // Suggerimenti di Lucien spenti: qui si prova il menu (Lucien: mascot_test.dart).
    overrides: [initialMascotProvider.overrideWithValue(const MascotSettings(tips: false))],
      child: MaterialApp(
        locale: Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsPage(),
      ),
    ));
    await tester.pumpAndSettle();
    final titleBefore = tester.getTopLeft(find.text('Torre · Impostazioni')).dy;
    final cardBefore = tester.getTopLeft(find.text('Account')).dy;

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Torre · Impostazioni')).dy, titleBefore,
        reason: 'il titolo non si muove');
    expect(find.text('Account').hitTestable(), findsNothing,
        reason: 'le card invece scorrono via sotto il titolo');
    expect(cardBefore, greaterThan(titleBefore));
  });
}
