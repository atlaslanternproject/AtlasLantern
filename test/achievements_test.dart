// Q11-6 (09/12/2026) — Traguardi: salvataggio sul dispositivo, una volta sola, "in arrivo"
// non ottenibili, avviso di Lucien solo con l'interruttore acceso, pagina con
// l'avanzamento di "Topo di biblioteca", avviso leggibile (oro su riquadro ≥ 4,5).
// Se fallisce: lib/features/achievements/.
import 'package:atlaslantern_flutter/compendium/domain/compendium_choices.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_choices_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:atlaslantern_flutter/features/achievements/domain/achievement.dart';
import 'package:atlaslantern_flutter/features/achievements/presentation/achievement_notice.dart';
import 'package:atlaslantern_flutter/features/achievements/presentation/achievements_page.dart';
import 'package:atlaslantern_flutter/features/achievements/provider/achievements_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(ProviderContainer c, Widget child) => UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AchievementNoticeHost(child: child),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('salvataggio: codici stabili, valori non validi scartati', () {
    final at = DateTime(2026, 12, 9);
    final s = AchievementState(enabled: false, unlocked: {Achievement.firstNat20: at});
    final back = AchievementState.fromMap(s.toMap());
    expect(back.enabled, isFalse);
    expect(back.unlocked[Achievement.firstNat20], at);
    expect(s.toMap()['unlocked'], {'first_nat20': at.millisecondsSinceEpoch});
    final bad = AchievementState.fromMap({'unlocked': {'sconosciuto': 1, 'bookworm': 'x'}});
    expect(bad.unlocked, isEmpty);
    expect(bad.enabled, isTrue);
  });

  test('una volta sola; "in arrivo" mai; avviso solo con l\'interruttore acceso', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final a = c.read(achievementsProvider.notifier);
    await a.unlock(Achievement.firstNat20);
    await a.unlock(Achievement.firstNat20);
    await a.unlock(Achievement.veteran);
    expect(c.read(achievementsProvider).unlocked.keys, [Achievement.firstNat20]);
    expect(c.read(achievementNoticeProvider), [Achievement.firstNat20]);
    await a.setEnabled(false);
    expect(c.read(achievementNoticeProvider), isEmpty);
    await a.unlock(Achievement.guideDone);
    expect(c.read(achievementsProvider).has(Achievement.guideDone), isTrue);
    expect(c.read(achievementNoticeProvider), isEmpty);
  });

  testWidgets('Lucien annuncia il traguardo, poi l\'avviso sparisce da solo', (tester) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(_app(c, const SizedBox()));
    await c.read(achievementsProvider.notifier).unlock(Achievement.guideDone);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('achievement-notice')), findsOneWidget);
    expect(find.text('Guida completata'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.byKey(const Key('achievement-notice')), findsNothing);
    expect(c.read(achievementNoticeProvider), isEmpty);
  });

  testWidgets('con "Riduci animazioni" del dispositivo l\'avviso resta (non sparisce subito)', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(_app(c, const SizedBox()));
    await c.read(achievementsProvider.notifier).unlock(Achievement.firstNat20);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('achievement-notice')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byKey(const Key('achievement-notice')), findsNothing);
  });

  testWidgets('pagina: avanzamento di Topo di biblioteca dalle voci aperte', (tester) async {
    final c = ProviderContainer(overrides: [
      initialCompendiumHistoryProvider
          .overrideWithValue(CompendiumHistory(opened: {for (var i = 0; i < 23; i++) 'v$i'})),
    ].cast());
    addTearDown(c.dispose);
    await tester.binding.setSurfaceSize(const Size(412, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(c, const AchievementsPage()));
    await tester.pumpAndSettle();
    for (final a in Achievement.values) {
      expect(find.byKey(Key('achievement-${a.key}')), findsOneWidget);
    }
    expect(find.text('23 di 50'), findsOneWidget);
    expect(find.text('In arrivo'), findsNWidgets(4));
  });

  test('scritta oro dell\'avviso leggibile (≥ 4,5) in ogni stile e tema', () {
    final fails = <String>[];
    for (final s in atlasStyles) {
      for (final light in [false, true]) {
        final p = buildAppTheme(style: s.id, light: light).extension<AtlasPalette>()!;
        if (contrastRatio(p.gold, p.raisedSurface) < 4.5) fails.add('${s.id} ${light ? 'chiaro' : 'scuro'}');
      }
    }
    expect(fails, isEmpty);
  });
}
