// Logo, nome breve e motto (decisione del 03/12/2026): il marchio mostra "ATLAS"
// e il motto; nome breve "Atlas" su sito, Android e Windows; icone generate.
// Se fallisce: atlas_brand.dart, web/manifest.json, AndroidManifest.xml o Runner.rc.
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_brand.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_wordmark.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('marchio con scritta e motto', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Center(child: AtlasBrand(showMotto: true))),
    ));
    // Dal 04/12/2026 la scritta ATLAS è disegnata (Λ senza barra): AtlasWordmark.
    expect(find.byType(AtlasWordmark), findsOneWidget);
    expect(find.text("Accendi la lanterna: l'avventura ti aspetta."), findsOneWidget);
    // I lettori di schermo leggono "Atlas" (e il motto), non le lettere spaziate.
    expect(find.bySemanticsLabel(RegExp('^Atlas')), findsOneWidget);
  });

  test('nome breve "Atlas" sulle piattaforme', () {
    expect(File('web/manifest.json').readAsStringSync(), contains('"short_name": "Atlas"'));
    expect(File('web/index.html').readAsStringSync(), contains('<title>Atlas</title>'));
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:label="Atlas"'));
    expect(File('windows/runner/main.cpp').readAsStringSync(), contains('L"Atlas"'));
  });

  test('icone dell\'app presenti', () {
    for (final f in [
      'web/favicon.png',
      'web/icons/Icon-512.png',
      'web/icons/Icon-maskable-512.png',
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      'windows/runner/resources/app_icon.ico',
    ]) {
      expect(File(f).existsSync(), isTrue, reason: f);
    }
  });
}
