// Test della tipografia (Uniformità, sotto-passo 3): le misure dei testi vengono
// solo da lib/core/theme/atlas_typography.dart (stili comuni).
// Se fallisce: nel file indicato usare AtlasText.<stile> al posto di fontSize.
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/atlas_typography.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stili comuni con le misure approvate', () {
    expect(AtlasText.pageTitle.fontSize, 28);
    expect(AtlasText.cardTitle.fontSize, 26);
    expect(AtlasText.button.fontSize, 18);
    expect(AtlasText.body.fontSize, 16);
    expect(AtlasText.subtitle.fontSize, 14);
    expect(AtlasText.caption.fontSize, 11);
    expect(AtlasText.sectionTitle.fontSize, 20);
    expect(AtlasText.optionTitle.fontSize, 18);
    expect(AtlasText.rollResult.fontSize, 42);
  });

  test('nessuna misura di testo scritta a mano fuori dal tema', () {
    const allowed = [
      'lib/core/theme/',
      'lib/l10n/',
      // 29/12/2026: scritte DISEGNATE sulla mappa (misura del disegno, non testo dell'interfaccia).
      'lib/core/widgets/maps/',
    ];
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || allowed.any(path.contains)) continue;
      if (f.readAsStringSync().contains('fontSize:')) offenders.add(path);
    }
    expect(offenders, isEmpty);
  });

  // Carattere dei titoli (approvato il 02/12/2026): Cinzel; con Lexend attivo, Lexend.
  for (final (font, expected) in [(null, atlasTitleFont), (atlasDyslexiaFont, atlasDyslexiaFont)]) {
    testWidgets('titoli in $expected (carattere dell\'app: $font)', (tester) async {
      late TextStyle style;
      await tester.pumpWidget(MaterialApp(
        theme: buildAppTheme(fontFamily: font),
        home: Builder(builder: (context) {
          style = AtlasText.cardTitle.withTitleFont(context);
          return const SizedBox();
        }),
      ));
      expect(style.fontFamily, expected);
      expect(style.fontSize, 26);
    });
  }

  test('testo normale in Alegreya, Lexend vince su tutto, cifre allineate', () {
    final normal = buildAppTheme();
    expect(normal.textTheme.bodyMedium?.fontFamily, atlasBodyFont);
    expect(buildAppTheme(fontFamily: atlasDyslexiaFont).textTheme.bodyMedium?.fontFamily,
        atlasDyslexiaFont);
    expect(normal.textTheme.bodyMedium?.fontFeatures,
        contains(const FontFeature.liningFigures()));
  });
}
