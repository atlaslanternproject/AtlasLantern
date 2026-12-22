// Daltonismo e alto contrasto cambiano DAVVERO i colori (correzione del 07/12/2026):
// anche i componenti Material (errori dei campi, pulsanti, interruttori, bordi)
// seguono la scelta; senza scelte i colori restano quelli di prima; dopo
// "Conferma" in Accessibilità la pagina si ridisegna con i colori nuovi.
// Se fallisce: core/theme/atlas_palette_adapt.dart (adaptScheme), app_theme.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/core/widgets/settings/atlas_settings_card.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/accessibility_settings_page.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _saturation(Color c) => HSVColor.fromColor(c).saturation;

void main() {
  test('senza scelte: colori Material identici a prima', () {
    final before = ColorScheme.fromSeed(
        seedColor: AtlasPalette.dark.primary, brightness: Brightness.dark);
    expect(buildAppTheme().colorScheme, before);
  });

  test('protanopia e deuteranopia: gli errori dei campi non sono più rossi', () {
    for (final mode in [colorVisionProtanopia, colorVisionDeuteranopia]) {
      final t = buildAppTheme(colorVision: mode);
      expect(t.colorScheme.error, t.extension<AtlasPalette>()!.error);
      expect(t.colorScheme.error, isNot(buildAppTheme().colorScheme.error));
    }
  });

  test('acromatopsia: pulsanti, interruttori ed errori senza colore', () {
    for (final light in [false, true]) {
      final cs = buildAppTheme(colorVision: colorVisionAchromatopsia, light: light).colorScheme;
      for (final c in [cs.primary, cs.secondary, cs.tertiary, cs.error]) {
        expect(_saturation(c), lessThan(0.05), reason: '$c');
      }
    }
  });

  test('alto contrasto: bordi e testi secondari dei componenti più marcati', () {
    final t = buildAppTheme(highContrast: true);
    final p = t.extension<AtlasPalette>()!;
    expect(t.colorScheme.outline, p.border);
    expect(t.colorScheme.onSurfaceVariant, p.textSecondary);
    expect(t.colorScheme.outline, isNot(buildAppTheme().colorScheme.outline));
  });

  testWidgets('Accessibilità: dopo Conferma la pagina usa i colori nuovi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: Consumer(builder: (context, ref, _) {
        final a = ref.watch(appearanceProvider); // come app.dart
        final theme = buildAppTheme(highContrast: a.highContrast, colorVision: a.colorVision);
        return MaterialApp(
          theme: theme,
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AccessibilitySettingsPage(),
        );
      }),
    ));
    await tester.pumpAndSettle();
    Color border() => tester.element(find.byType(AtlasSettingsCard).last).atlas.border;
    final before = border();
    await tester.tap(find.byType(Switch).last); // Alto contrasto (solo bozza)
    await tester.pumpAndSettle();
    expect(border(), before);
    await tester.tap(find.text('Conferma'));
    await tester.pumpAndSettle();
    expect(border(), buildAppTheme(highContrast: true).extension<AtlasPalette>()!.border);
  });
}
