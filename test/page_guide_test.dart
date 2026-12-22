// Guide di Lucien per pagina (09/12/2026): la guida della Biblioteca compare la prima
// volta con l'elemento evidenziato; "Rivedi" riparte dal primo passo, la fine e "Non
// mostrare più" la segnano vista, "Salta" la chiude solo per ora, il "?" la fa
// rivedere; con i suggerimenti spenti non compare; la guida iniziale con "Salta" torna
// alla prossima apertura. Se fallisce: features/mascot/presentation/guide/.
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/compendium_home_page.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/changelog/whats_new.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/guide/guide_overlay.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/guide/guide_steps.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/guide/spotlight_painter.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide_gate.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/guide_session_provider.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(WidgetTester t, Widget home, {MascotSettings? mascot}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = const Size(412, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      mascotAccountProvider.overrideWithValue('acc'),
      initialMascotProvider.overrideWithValue(mascot ?? const MascotSettings(guideSeenBy: {'acc'})),
      currentVersionProvider.overrideWith((ref) async => '0.1.0'),
      compendiumProvider.overrideWith((ref) async => CompendiumData(const [])),
    ],
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: w!),
      home: home,
    ),
  ));
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
}

Rect? _hole(WidgetTester t) =>
    (t.widget<CustomPaint>(find.descendant(of: find.byType(GuideOverlay), matching: find.byType(CustomPaint)).first)
            .painter! as SpotlightPainter)
        .holes
        .firstOrNull;

void main() {
  late AppLocalizations l;
  setUpAll(() async => l = await AppLocalizations.delegate.load(const Locale('it')));

  testWidgets('Biblioteca: passi con l\'elemento evidenziato, Rivedi, fine = vista', (t) async {
    final c = await _pump(t, const CompendiumHomePage());
    expect(pageGuideSteps[PageGuides.library]!.length, inInclusiveRange(1, 3));
    expect(find.text(l.libraryGuide1), findsOneWidget);
    final search = t.getRect(find.byType(TextField));
    expect(_hole(t)!.contains(search.center), isTrue, reason: 'la ricerca è nel riquadro luminoso');
    expect(find.byKey(const Key('guide-replay')), findsNothing, reason: 'al primo passo non serve');
    await t.tap(find.byKey(const Key('guide-next')));
    await t.pumpAndSettle();
    expect(find.text(l.libraryGuide2), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-replay')));
    await t.pumpAndSettle();
    expect(find.text(l.libraryGuide1), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-next')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('guide-next')));
    await t.pumpAndSettle();
    expect(find.byType(GuideOverlay), findsNothing);
    expect(c.read(mascotProvider).tipSeen(pageGuideSeenId(PageGuides.library)), isTrue);
  });

  testWidgets('"Salta" chiude per ora, il "?" la fa rivedere, "Non mostrare più" la salva', (t) async {
    final c = await _pump(t, const CompendiumHomePage());
    await t.tap(find.byKey(const Key('guide-skip')));
    await t.pumpAndSettle();
    expect(find.byType(GuideOverlay), findsNothing);
    expect(c.read(mascotProvider).tipSeen(pageGuideSeenId(PageGuides.library)), isFalse);
    await t.tap(find.byKey(const Key('page-guide-replay-library')));
    await t.pumpAndSettle();
    expect(find.text(l.libraryGuide1), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-never')));
    await t.pumpAndSettle();
    expect(find.byType(GuideOverlay), findsNothing);
    expect(c.read(mascotProvider).tipSeen(pageGuideSeenId(PageGuides.library)), isTrue);
  });

  testWidgets('suggerimenti spenti: niente guida della pagina', (t) async {
    await _pump(t, const CompendiumHomePage(), mascot: const MascotSettings(tips: false, guideSeenBy: {'acc'}));
    expect(find.byType(GuideOverlay), findsNothing);
  });

  testWidgets('guida iniziale: "Salta" torna alla prossima apertura, "Non mostrare più" no', (t) async {
    final c = await _pump(t, const Scaffold(body: LucienGuideGate(child: Text('casa'))),
        mascot: const MascotSettings());
    expect(find.byType(LucienGuide), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-skip')));
    await t.pumpAndSettle();
    expect(find.byType(LucienGuide), findsNothing);
    expect(c.read(mascotProvider).guideSeen('acc'), isFalse, reason: 'tornerà alla prossima apertura');
    c.read(guideSessionProvider.notifier).replay(startGuideId); // nuova apertura simulata
    c.invalidate(guideSessionProvider);
    await t.pumpAndSettle();
    expect(find.byType(LucienGuide), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-never')));
    await t.pumpAndSettle();
    expect(c.read(mascotProvider).guideSeen('acc'), isTrue);
  });
}
