// Misure per telefono, tablet e computer (Uniformità, sotto-passo 4): valori
// approvati il 02/12/2026 e comportamento della navigazione e delle pagine.
// Se fallisce: lib/core/theme/atlas_layout.dart, core/widgets/navigation/atlas_navigation.dart
// o core/widgets/layout/atlas_fixed_header_page.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_layout.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_bottom_bar.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_navigation.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_side_bar.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home) => ProviderScope(
      child: MaterialApp(
        theme: appTheme,
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

void _size(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('soglie, margini e larghezze approvati', () {
    expect(AtlasLayout.formFactor(390), AtlasFormFactor.phone);
    expect(AtlasLayout.formFactor(600), AtlasFormFactor.tablet);
    expect(AtlasLayout.formFactor(1100), AtlasFormFactor.computer);
    expect([390.0, 820.0, 1440.0].map(AtlasLayout.pageMargin), [16, 24, 32]);
    expect(AtlasLayout.listMaxWidth(820), 720);
    expect(AtlasLayout.listMaxWidth(1440), 840);
    expect(AtlasLayout.formMaxWidth, 480);
    expect(AtlasLayout.minTouchTarget, 48);
  });

  test('immagine d\'ingresso: al massimo il 40% dell\'altezza su tablet e computer', () {
    expect(AtlasLayout.heroHeight(390, 844), closeTo(390 * 9 / 16, .01));
    expect(AtlasLayout.heroHeight(1440, 900), 360);
    expect(AtlasLayout.heroHeight(820, 1180), closeTo(820 * 9 / 16, .01));
  });

  test('modulo centrato: largo 480 su tablet, margine 16 sul telefono', () {
    expect(AtlasLayout.sideInset(820, AtlasLayout.formMaxWidth), 170);
    expect(AtlasLayout.sideInset(390, AtlasLayout.formMaxWidth), 16);
  });

  for (final (name, width, bottom) in [
    ('telefono', 390.0, true),
    ('tablet', 820.0, false),
    ('computer', 1440.0, false),
  ]) {
    testWidgets('navigazione su $name: ${bottom ? "barra in basso" : "barra laterale"}',
        (tester) async {
      _size(tester, width, 800);
      await tester.pumpWidget(_app(AtlasNavigation(
        currentIndex: 4,
        onTap: (_) {},
        child: const SizedBox(),
      )));
      expect(find.byType(AtlasBottomBar), bottom ? findsOneWidget : findsNothing);
      expect(find.byType(AtlasSideBar), bottom ? findsNothing : findsOneWidget);
      expect(find.text('Torre'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }

  testWidgets('Impostazioni su computer: elenco centrato, largo al massimo 840',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    _size(tester, 1440, 900);
    await tester.pumpWidget(_app(const SettingsPage()));
    await tester.pumpAndSettle();
    final card = tester.getRect(find.text('Account'));
    expect(card.left, greaterThanOrEqualTo((1440 - 840) / 2));
    final title = tester.getTopLeft(find.text('Torre · Impostazioni'));
    expect(title.dx, greaterThanOrEqualTo((1440 - 840) / 2),
        reason: 'titolo allineato con l\'elenco');
  });
}
