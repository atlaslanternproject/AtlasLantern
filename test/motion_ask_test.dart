// Domanda di Lucien sulle animazioni del sistema (decisione del 09/12/2026, DA-CONFERMARE 33):
// compare solo se il sistema chiede meno movimento e l'interruttore dell'app è spento,
// UNA volta sola; "Sì" accende Riduci animazioni, "No" non cambia niente.
// Se fallisce: lib/features/mascot/presentation/lucien_motion_ask.dart.
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_motion_ask.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProviderContainer _container({bool system = true, bool appSwitch = false, Set<String> seen = const {}}) {
  final c = ProviderContainer(overrides: [
    systemReducedMotionProvider.overrideWithValue(system),
    initialAppearanceProvider.overrideWithValue(AppearanceSettings(reduceMotion: appSwitch)),
    initialMascotProvider.overrideWithValue(MascotSettings(seenTips: seen)),
  ]);
  addTearDown(c.dispose);
  return c;
}

Future<void> _pump(WidgetTester t, ProviderContainer c) async {
  await t.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: const MaterialApp(
      locale: Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: LucienMotionAsk()),
    ),
  ));
  await t.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('si chiede solo con il sistema che riduce, interruttore spento e mai chiesto', () {
    expect(_container().read(motionAskVisibleProvider), isTrue);
    expect(_container(system: false).read(motionAskVisibleProvider), isFalse);
    expect(_container(appSwitch: true).read(motionAskVisibleProvider), isFalse);
    expect(_container(seen: {motionAskId}).read(motionAskVisibleProvider), isFalse);
  });

  testWidgets('"Sì": accende Riduci animazioni e non lo chiede più', (t) async {
    final c = _container();
    await _pump(t, c);
    await t.tap(find.byKey(const Key('motion-yes')));
    await t.pump();
    expect(c.read(appearanceProvider).reduceMotion, isTrue);
    expect(c.read(motionAskVisibleProvider), isFalse);
  });

  testWidgets('"No": le animazioni restano e non lo chiede più', (t) async {
    final c = _container();
    await _pump(t, c);
    await t.tap(find.byKey(const Key('motion-no')));
    await t.pump();
    expect(c.read(appearanceProvider).reduceMotion, isFalse);
    expect(c.read(mascotProvider).seenTips, contains(motionAskId));
    expect(c.read(motionAskVisibleProvider), isFalse);
  });
}
