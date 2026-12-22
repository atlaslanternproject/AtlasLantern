// Icone del proprietario nei pop-up (22/12/2026): con [iconAsset] il pop-up comune mostra
// l'icona di AtlasIcons, stessa misura (40) e stesso colore del simbolo di sistema; senza,
// resta tutto come prima. I pop-up "distruttivi" mostrano sempre Lucien serio.
// Se fallisce: lib/core/widgets/feedback/atlas_popup.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/feedback/atlas_popup.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/atlas_icon.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<BuildContext> _app(WidgetTester t) async {
  late BuildContext ctx;
  await t.pumpWidget(ProviderScope(
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }),
    ),
  ));
  return ctx;
}

void main() {
  testWidgets('con iconAsset: icona del proprietario a 40 px', (t) async {
    final ctx = await _app(t);
    showAtlasMessage(ctx, 'Prova', iconAsset: AtlasIcons.setFaq);
    await t.pumpAndSettle();
    final icon = t.widget<AtlasIcon>(find.byType(AtlasIcon));
    expect(icon.asset, AtlasIcons.setFaq);
    expect(icon.size, 40);
  });

  testWidgets('senza iconAsset: il simbolo di sistema come prima', (t) async {
    final ctx = await _app(t);
    showAtlasMessage(ctx, 'Prova', icon: Icons.info_outline);
    await t.pumpAndSettle();
    expect(find.byType(AtlasIcon), findsNothing);
    expect(t.widget<Icon>(find.byIcon(Icons.info_outline)).size, 40);
  });

  testWidgets('distruttivo: Lucien serio al posto dell\'icona', (t) async {
    final ctx = await _app(t);
    showAtlasConfirm(ctx, title: 'T', message: 'M', confirmText: 'Ok', destructive: true, iconAsset: AtlasIcons.setTrash);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('popup-lucien')), findsOneWidget);
    expect(find.byType(AtlasIcon), findsNothing);
  });
}
