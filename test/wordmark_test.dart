// Logo (04/12/2026): la scritta ATLAS è disegnata (AtlasWordmark, A senza barra Λ),
// non è un testo; per i lettori di schermo il logo si chiama sempre "Atlas".
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_brand.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_wordmark.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_wordmark_path.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AtlasBrand usa la scritta disegnata e si chiama "Atlas"', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: Center(child: AtlasBrand())),
    ));
    expect(find.byType(AtlasWordmark), findsOneWidget);
    expect(find.text('ATLAS'), findsNothing);
    expect(find.bySemanticsLabel('Atlas'), findsOneWidget);
    semantics.dispose();
  });

  test('la A della scritta non ha la barra orizzontale', () {
    // La barra della A di Cinzel sta tra y -273 e -243, x 187-500: lì non c'è nulla.
    final path = buildAtlasWordmarkPath();
    expect(path.contains(const Offset(340, -258)), isFalse);
    // Le due gambe della A ci sono.
    expect(path.contains(const Offset(600, -100)), isTrue);
    expect(atlasWordmarkWidth, greaterThan(3000));
  });
}
