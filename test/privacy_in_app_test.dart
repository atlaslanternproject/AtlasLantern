// Informativa nell'app (08/12/2026): stesso testo e stessa data della pagina pubblica
// /privacy. Titolo (con la data) e titoletti dell'app = <h1>/<h2> del file
// web/privacy/index.html; se divergono la prova fallisce (rigenerare con
// PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart).
import 'dart:io';
import 'package:atlaslantern_flutter/core/legal/legal_sections.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/privacy_policy_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

String _unesc(String s) =>
    s.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&amp;', '&');

/// Titoli <h1>/<h2> dell'articolo di una lingua nel file pubblico.
List<String> _webHeadings(String lang) {
  final html = File('web/privacy/index.html').readAsStringSync();
  final start = html.indexOf('<article id="$lang"');
  final article = html.substring(start, html.indexOf('</article>', start));
  return [for (final m in RegExp(r'<h[12]>(.*?)</h[12]>').allMatches(article)) _unesc(m.group(1)!)];
}

void main() {
  for (final lang in ['it', 'en']) {
    testWidgets('$lang: titolo, data e titoletti uguali alla pagina pubblica', (t) async {
      t.view.physicalSize = const Size(1000, 20000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        theme: buildAppTheme(),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PrivacyPolicyPage(),
      ));
      await t.pumpAndSettle();
      final doc = parseLegalText(lookupAppLocalizations(Locale(lang)).privacyPolicyBody);
      final app = [doc.title, for (final s in doc.sections) if (s.heading != null) s.heading!];
      expect(app, _webHeadings(lang), reason: 'testo diverso tra app e pagina pubblica');
      for (final h in app) {
        expect(find.text(h), findsOneWidget, reason: 'manca nella pagina dell\'app');
      }
    });
  }
}
