// Immagini caricate viste in grande (31/12/2026): si apre, si ingrandisce, si chiude in tutti i modi;
// senza immagine, o se non si carica, non si apre niente. Se fallisce:
// lib/core/widgets/media/atlas_image_viewer.dart.
import 'package:atlaslantern_flutter/core/widgets/media/atlas_image_viewer.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

final Uint8List _jpeg = img.encodeJpg(img.fill(img.Image(width: 324, height: 512), color: img.ColorRgb8(90, 40, 120)));
final _open = find.byKey(const Key('image-open')), _large = find.byKey(const Key('image-large'));

Future<void> _pump(WidgetTester t, ImageProvider? image, {Size size = const Size(390, 844), bool still = false}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    locale: const Locale('it'),
    theme: buildAppTheme(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: still), child: child!),
    home: Scaffold(body: Center(child: AtlasZoomableImage(image: image, label: 'Ritratto', child: const SizedBox(width: 100, height: 148)))),
  ));
}

/// Il caricamento dell'immagine è vero: serve [WidgetTester.runAsync].
Future<void> _tapOpen(WidgetTester t) async {
  await t.tap(_open);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pumpAndSettle();
}

double _scale(WidgetTester t) => t.widget<InteractiveViewer>(find.byType(InteractiveViewer)).transformationController!.value.getMaxScaleOnAxis();

void main() {
  for (final size in const [Size(320, 568), Size(390, 844), Size(844, 390), Size(1280, 800)]) {
    testWidgets('si apre dentro lo schermo ${size.width.toInt()} px e la X è libera', (t) async {
      await _pump(t, MemoryImage(_jpeg), size: size);
      await _tapOpen(t);
      final r = t.getRect(_large);
      expect(r.width / r.height, closeTo(324 / 512, .02));
      expect(r.longestSide, greaterThan(size.shortestSide * .6));
      expect((Offset.zero & size).contains(r.topLeft) && (Offset.zero & size).contains(r.bottomRight), isTrue);
      expect(t.getSize(find.byKey(const Key('image-close'))).shortestSide, greaterThanOrEqualTo(48));
      expect(r.overlaps(t.getRect(find.byKey(const Key('image-close')))), isFalse);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('si chiude con X, tocco fuori, Esc e indietro; il tocco sull\'immagine non chiude', (t) async {
    await _pump(t, MemoryImage(_jpeg));
    for (final close in <Future<void> Function()>[
      () => t.tap(find.byKey(const Key('image-close'))),
      () => t.tapAt(const Offset(195, 830)),
      () => t.sendKeyEvent(LogicalKeyboardKey.escape),
      () async => t.binding.handlePopRoute(),
    ]) {
      await _tapOpen(t);
      expect(_large, findsOneWidget);
      await t.tap(_large);
      await t.pumpAndSettle(const Duration(milliseconds: 400));
      expect(_large, findsOneWidget);
      await close();
      await t.pumpAndSettle();
      expect(_large, findsNothing);
    }
  });

  for (final still in [false, true]) {
    testWidgets('doppio tocco ingrandisce e torna indietro${still ? ', senza animazioni' : ''}', (t) async {
      await _pump(t, MemoryImage(_jpeg), still: still);
      await _tapOpen(t);
      for (final wanted in [2.0, 1.0]) {
        await t.tapAt(const Offset(195, 422));
        await t.pump(const Duration(milliseconds: 80));
        await t.tapAt(const Offset(195, 422));
        if (still) {
          await t.pump();
          expect(_scale(t), closeTo(wanted, .01), reason: 'subito, senza movimento');
        }
        await t.pumpAndSettle(const Duration(milliseconds: 400));
        expect(_scale(t), closeTo(wanted, .01));
      }
    });
  }

  testWidgets('due dita e rotella ingrandiscono', (t) async {
    await _pump(t, MemoryImage(_jpeg));
    await _tapOpen(t);
    final a = await t.startGesture(const Offset(185, 422)), b = await t.startGesture(const Offset(205, 422));
    await a.moveBy(const Offset(-60, 0));
    await b.moveBy(const Offset(60, 0));
    await a.up();
    await b.up();
    await t.pumpAndSettle();
    final pinched = _scale(t);
    expect(pinched, greaterThan(1.3));
    await t.sendEventToBinding(const PointerScrollEvent(position: Offset(195, 422), scrollDelta: Offset(0, 100)));
    await t.pumpAndSettle();
    expect(_scale(t), lessThan(pinched));
  });

  testWidgets('senza immagine, o se non si carica, non si apre niente', (t) async {
    await _pump(t, null);
    expect(_open, findsNothing);
    await _pump(t, MemoryImage(Uint8List.fromList([1, 2, 3])));
    await _tapOpen(t);
    expect(_large, findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('chi usa la lettura dello schermo sente che si apre', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, MemoryImage(_jpeg));
    expect(t.getSemantics(find.byType(AtlasZoomableImage)), isSemantics(label: 'Ritratto: apri in grande', isButton: true, hasTapAction: true));
    await _tapOpen(t);
    expect(find.bySemanticsLabel('Ritratto'), findsOneWidget);
    expect(find.byTooltip('Chiudi l\'immagine'), findsOneWidget);
    handle.dispose();
  });
}
