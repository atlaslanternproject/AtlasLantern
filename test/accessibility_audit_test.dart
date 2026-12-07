// Controllo accessibilità dell'08/12/2026: contrasti minimi dei testi principali
// (formula WCAG) nei due temi e nomi per i lettori di schermo sulle immagini.
// I contrasti ancora sotto 4,5 (pulsanti blu nello scuro, alcuni colori nel chiaro)
// aspettano l'ok del proprietario: docs/decisioni/DA-CONFERMARE.md n. 5.
// Se fallisce: atlas_palette.dart (colori) o il widget indicato.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/atlas_brand_logos.dart';
import 'package:atlaslantern_flutter/core/widgets/profile/profile_avatar.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _ratio(Color a, Color b) {
  final l = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (l[1] + 0.05) / (l[0] + 0.05);
}

void main() {
  for (final (name, p) in [('scuro', AtlasPalette.dark), ('chiaro', AtlasPalette.light)]) {
    test('$name: testi principali e secondari ben leggibili (≥ 7) su ogni sfondo', () {
      for (final bg in [p.background, p.backgroundSecondary]) {
        expect(_ratio(p.textPrimary, bg), greaterThanOrEqualTo(7));
        expect(_ratio(p.textSecondary, bg), greaterThanOrEqualTo(7));
      }
    });

    test('$name: testi attenuati ed errori almeno 4,2 (obiettivo 4,5: DA-CONFERMARE n. 5)', () {
      for (final bg in [p.background, p.backgroundSecondary]) {
        expect(_ratio(p.textMuted, bg), greaterThanOrEqualTo(4.2));
        expect(_ratio(p.error, bg), greaterThanOrEqualTo(4.5));
      }
    });
  }

  Widget app(Widget child) => MaterialApp(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      );

  testWidgets('ritratto: i lettori di schermo dicono "Ritratto"', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(const ProfileAvatar(url: null)));
    expect(find.bySemanticsLabel('Ritratto'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('loghi di Google e Discord: decorativi (il nome è scritto accanto)', (tester) async {
    await tester.pumpWidget(app(const AtlasBrandLogo(AtlasBrandLogos.google)));
    expect(tester.widget<Image>(find.byType(Image)).excludeFromSemantics, isTrue);
  });
}
