// Domande frequenti presentate da Lucien (09/12/2026): toccando una domanda compare il
// fumetto con la risposta giusta; il testo compare un po' alla volta, un tocco lo mostra
// tutto, un altro chiude; risposte lunghe in battute con "Avanti"; con "Riduci
// animazioni" tutto subito. Le battute non tagliano né aggiungono parole.
// Se fallisce: lib/features/mascot/presentation/lucien_faq.dart o domain/battute.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/atlas_speech_bubble.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/atlas_mascot.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/battute.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/faq_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _it = AppLocalizationsIt();

Widget _app({bool still = false}) => ProviderScope(
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: child!,
        ),
        home: const FaqPage(),
      ),
    );

AtlasSpeechBubble _bubble(WidgetTester t) => t.widget(find.byType(AtlasSpeechBubble));

void main() {
  test('battute: solo tra una frase e l\'altra, niente parole perse', () {
    final long = List.generate(12, (i) => 'Frase numero $i di prova abbastanza lunga.').join(' ');
    final parts = splitBattute(long);
    expect(parts.length, greaterThan(1));
    expect(parts.every((p) => p.length <= battutaMaxChars), isTrue);
    expect(parts.join(' '), long);
    expect(splitBattute('Breve.'), ['Breve.']);
  });

  testWidgets('tocco su una domanda: Lucien dice la risposta giusta, poco alla volta', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('faq-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final b = _bubble(tester);
    expect(b.text, contains(_it.faqA1.split('.').first));
    expect(b.text, startsWith(_it.faqLucienOpen1));
    expect(b.visibleChars, lessThan(b.text.length)); // sta ancora "parlando"
    // La domanda è in cima al fumetto (22/12/2026).
    expect(find.descendant(of: find.byType(AtlasSpeechBubble), matching: find.text(_it.faqQ1)), findsOneWidget);
    await tester.tap(find.byKey(const Key('faq-lucien')));
    await tester.pump();
    expect(_bubble(tester).visibleChars, _bubble(tester).text.length); // tutto
    await tester.tap(find.byKey(const Key('faq-lucien')));
    await tester.pumpAndSettle();
    expect(find.byType(AtlasSpeechBubble), findsNothing); // chiuso
  });

  testWidgets('"Riduci animazioni": testo subito intero; battute con Avanti', (tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(still: true));
    await tester.pumpAndSettle();
    // Una risposta lunga (FAQ 30: più battute).
    await tester.scrollUntilVisible(find.byKey(const Key('faq-29')), 300);
    await tester.tap(find.byKey(const Key('faq-29')));
    await tester.pumpAndSettle();
    final parts = splitBattute(_it.faqA30);
    expect(parts.length, greaterThan(1));
    expect(_bubble(tester).visibleChars, _bubble(tester).text.length);
    expect(find.text('1 di ${parts.length}'), findsOneWidget);
    final question = find.byKey(const Key('faq-question'));
    expect(tester.widget<Text>(question).data, _it.faqQ30);
    final lucien = tester.getRect(find.byType(AtlasMascot));
    await tester.tap(find.byKey(const Key('faq-next')));
    await tester.pumpAndSettle();
    expect(_bubble(tester).text, parts[1]);
    // Dopo "Avanti": stessa domanda in cima e Lucien fermo in basso, nello stesso posto.
    expect(tester.widget<Text>(question).data, _it.faqQ30);
    expect(tester.getRect(find.byType(AtlasMascot)), lucien);
    expect(lucien.bottom, greaterThan(900 - 200));
  });
}
