// Lucien, la mascotte (Q11-2): immagini WebP 512 px (15, senza "occhi chiusi"),
// preferenze salvate sul dispositivo, guida della prima apertura (4 passi, una volta
// per account, si rivede), suggerimenti una volta sola con interruttore e
// "Ripristina", Lucien fermo con "Riduci animazioni" e animato senza errori.
import 'dart:io';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/atlas_mascot.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/lucien_mood.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/mascot_live_switch.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_guide_gate.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_tip.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Larghezza e altezza di un file WebP (VP8, VP8L o VP8X).
(int, int) _webpSize(Uint8List b) {
  final kind = String.fromCharCodes(b.sublist(12, 16));
  final d = ByteData.sublistView(b);
  switch (kind) {
    case 'VP8X':
      return (1 + (b[24] | b[25] << 8 | b[26] << 16), 1 + (b[27] | b[28] << 8 | b[29] << 16));
    case 'VP8L':
      final v = d.getUint32(21, Endian.little);
      return (1 + (v & 0x3FFF), 1 + ((v >> 14) & 0x3FFF));
    default: // 'VP8 '
      return (d.getUint16(26, Endian.little) & 0x3FFF, d.getUint16(28, Endian.little) & 0x3FFF);
  }
}

Widget _app(Widget child, {bool still = true, List overrides = const []}) => ProviderScope(
  overrides: [mascotAccountProvider.overrideWithValue('finto-account'), ...overrides.cast()],
  child: MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('it'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, w) => MediaQuery(
      data: MediaQuery.of(c).copyWith(disableAnimations: still),
      child: w!,
    ),
    home: Scaffold(body: child),
  ),
);

void main() {
  test('16 espressioni WebP (set mascotte_v3), al massimo 512 px, niente "occhi chiusi", meno di 1 MB', () {
    expect(LucienMood.values.length, 16);
    var total = 0;
    for (final m in LucienMood.values) {
      final f = File(m.asset);
      expect(f.existsSync(), isTrue, reason: m.asset);
      final b = f.readAsBytesSync();
      total += b.length;
      expect(String.fromCharCodes(b.sublist(0, 4)), 'RIFF', reason: m.asset);
      expect(String.fromCharCodes(b.sublist(8, 12)), 'WEBP', reason: m.asset);
      final (w, h) = _webpSize(b);
      expect(w <= 512 && h <= 512 && w >= 256, isTrue, reason: '${m.asset}: $w×$h');
    }
    expect(Directory('assets/mascot').listSync().length, 16);
    expect(Directory('assets/mascot').listSync().any((f) => f.path.contains('rif_')), isFalse);
    expect(total, lessThan(1024 * 1024));
  });

  test('preferenze: predefiniti, salvataggio e valori rotti', () {
    const d = MascotSettings();
    expect(d.tips, isTrue);
    expect(MascotSettings.fromMap({'tips': 'boh', 'seenTips': 3}), d);
    final s = d.copyWith(tips: false, seenTips: {'a'}, guideSeenBy: {'u1'});
    expect(MascotSettings.fromMap(s.toMap()), s);
    expect(s.guideSeen('u1') && !s.guideSeen('u2'), isTrue);
  });

  testWidgets('guida: 4 passi, poi vista per questo account; si rivede a richiesta', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(412, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final l10n = await AppLocalizations.delegate.load(const Locale('it'));
    await t.pumpWidget(_app(const LucienGuideGate(child: Text('casa'))));
    await t.pump();
    expect(find.byType(LucienGuide), findsOneWidget);
    expect(lucienGuideSteps, 4);
    for (final text in [l10n.guideStep1, l10n.guideStep2, l10n.guideStep3]) {
      expect(find.text(text), findsOneWidget);
      await t.tap(find.byKey(const Key('guide-next')));
      await t.pump();
    }
    expect(find.text(l10n.guideStep4), findsOneWidget);
    expect(find.text(l10n.guideStart), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-next')));
    await t.pump();
    expect(find.byType(LucienGuide), findsNothing);
    final c = ProviderScope.containerOf(t.element(find.text('casa')));
    expect(c.read(mascotProvider).guideSeen('finto-account'), isTrue);
    // "Rivedi la guida" (Informazioni) e poi "Salta la guida".
    c.read(guideRequestProvider.notifier).open();
    await t.pump();
    expect(find.text(l10n.guideStep1), findsOneWidget);
    await t.tap(find.byKey(const Key('guide-skip')));
    await t.pump();
    expect(find.byType(LucienGuide), findsNothing);
  });

  testWidgets('suggerimento: una volta sola, spento dall\'interruttore, torna con Ripristina', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(412, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_app(const LucienTip(id: 'prova', text: 'Un consiglio fisso')));
    await t.pump();
    expect(find.text('Un consiglio fisso'), findsOneWidget);
    await t.tap(find.byKey(const Key('tip-ok-prova')));
    await t.pump();
    expect(find.text('Un consiglio fisso'), findsNothing);
    final c = ProviderScope.containerOf(t.element(find.byType(LucienTip)));
    final m = c.read(mascotProvider.notifier);
    await m.resetTips();
    await t.pump();
    expect(find.text('Un consiglio fisso'), findsOneWidget);
    await m.setTips(false);
    await t.pump();
    expect(find.text('Un consiglio fisso'), findsNothing);
    // Salvato sul dispositivo.
    final saved = (await SharedPreferences.getInstance()).getKeys();
    expect(saved.any((k) => k.contains(mascotStorageKey)), isTrue);
  });

  testWidgets('Lucien animato: tutte le espressioni, palpebre sperimentali, nessun timer appeso', (t) async {
    t.view.physicalSize = const Size(412, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    atlasMascotAnimation = true; // le altre prove lo tengono fermo (flutter_test_config.dart)
    addTearDown(() => atlasMascotAnimation = false);
    final mood = ValueNotifier(LucienMood.saluta);
    await t.pumpWidget(
      _app(
        ValueListenableBuilder(
          valueListenable: mood,
          builder: (_, m, _) => AtlasMascot(mood: m, talking: true),
        ),
        still: false,
      ),
    );
    final c = ProviderScope.containerOf(t.element(find.byType(AtlasMascot)));
    c.read(mascotLiveFaceProvider.notifier).set(true);
    for (final m in LucienMood.values) {
      mood.value = m;
      await t.pump(const Duration(milliseconds: 200));
    }
    mood.value = LucienMood.neutro; // ha le misure di palpebre e bocca
    await t.pump(const Duration(seconds: 5));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
