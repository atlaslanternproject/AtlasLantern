// Novità con Lucien (09/12/2026): compaiono una volta per versione, dopo la guida e mai
// insieme; la versione si segna come vista SOLO quando l'utente chiude o salta il
// fumetto (correzione del difetto per cui le Novità si perdevano se all'avvio la
// guida sembrava dover partire). Se fallisce: core/changelog/whats_new.dart o
// features/mascot/presentation/lucien_guide_gate.dart.
import 'package:atlaslantern_flutter/core/changelog/changelog.dart';
import 'package:atlaslantern_flutter/core/changelog/whats_new.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide_gate.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_news.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _entry = ChangelogEntry(version: '0.9.0', date: '2026-12-09', lines: {
  'it': ['Riga fissa di prova'],
  'en': ['Fixed test line'],
});

List _overrides({String version = '0.9.0'}) => [
      currentVersionProvider.overrideWith((ref) async => version),
      changelogProvider.overrideWith((ref) async => [_entry]),
    ];

Future<String?> _seen() async => (await SharedPreferences.getInstance()).getString(whatsNewStorageKey);

void main() {
  test('regola: prima installazione no, versione nuova sì, stessa versione no', () {
    expect(decideWhatsNew(lastSeen: null, current: '0.5.0'), isFalse);
    expect(decideWhatsNew(lastSeen: '0.4.0', current: '0.5.0'), isTrue);
    expect(decideWhatsNew(lastSeen: '0.5.0', current: '0.5.0'), isFalse);
  });

  test('la versione si segna vista solo quando il fumetto si chiude', () async {
    SharedPreferences.setMockInitialValues({whatsNewStorageKey: '0.8.0'});
    final c = ProviderContainer(overrides: _overrides().cast());
    addTearDown(c.dispose);
    expect(await c.read(whatsNewProvider.future), _entry);
    expect(await _seen(), '0.8.0', reason: 'solo letta, non ancora vista');
    await c.read(whatsNewProvider.notifier).dismiss();
    expect(await _seen(), '0.9.0');
    final again = ProviderContainer(overrides: _overrides().cast());
    addTearDown(again.dispose);
    expect(await again.read(whatsNewProvider.future), isNull, reason: 'una volta sola');
  });

  test('prima installazione: niente Novità, la versione si ricorda', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: _overrides().cast());
    addTearDown(c.dispose);
    expect(await c.read(whatsNewProvider.future), isNull);
    expect(await _seen(), '0.9.0');
  });

  testWidgets('prima la guida, poi le Novità (mai insieme); "Salta" le segna viste', (t) async {
    SharedPreferences.setMockInitialValues({whatsNewStorageKey: '0.8.0'});
    t.view.physicalSize = const Size(412, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [
        mascotAccountProvider.overrideWithValue('nuovo'),
        initialMascotProvider.overrideWithValue(const MascotSettings()),
        ..._overrides().cast(),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: w!),
        home: const Scaffold(body: LucienGuideGate(child: Text('casa'))),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.byType(LucienGuide), findsOneWidget);
    expect(find.byType(LucienNews), findsNothing, reason: 'mai insieme alla guida');
    expect(await _seen(), '0.8.0', reason: 'durante la guida le Novità non si perdono');
    await t.tap(find.byKey(const Key('guide-skip')));
    await t.pumpAndSettle();
    expect(find.byType(LucienNews), findsOneWidget);
    // Primo pezzo: titolo e presentazione; la prima riga arriva con Avanti.
    await t.tap(find.byKey(const Key('news-next')));
    await t.pump();
    expect(find.textContaining('Riga fissa di prova'), findsOneWidget);
    await t.tap(find.byKey(const Key('news-skip')));
    await t.pumpAndSettle();
    expect(find.byType(LucienNews), findsNothing);
    expect(await _seen(), '0.9.0');
  });
}
