// Riquadro di errore unico (AtlasErrorBox, Uniformità sotto-passo 5):
// - mostra il messaggio e il codice tecnico (es. auth/...);
// - nessuna pagina disegna più errori "a mano" con il colore di errore
//   (solo la tavolozza e il riquadro comune lo usano).
// Se fallisce: un file nuovo usa errorBase invece di AtlasErrorBox.
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/feedback/atlas_error_box.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('il riquadro mostra perché, cosa fare e il codice', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
        body: AtlasErrorBox(message: 'Email o password errate', code: 'auth/invalid-credential'),
      ),
    ));
    expect(find.text('Email o password errate'), findsOneWidget);
    expect(find.text('Codice: auth/invalid-credential'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  test('nessun riquadro di errore scritto a mano nelle pagine', () {
    final allowed = {'atlas_palette.dart', 'atlas_palette_adapt.dart', 'atlas_error_box.dart', 'atlas_colors.dart'};
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !allowed.contains(f.uri.pathSegments.last))
        .where((f) => f.readAsStringSync().contains('errorBase'))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty);
  });
}
