// Icone a due versioni (08/12/2026 sera): le cartelle "_light" hanno gli STESSI file
// delle originali (incantesimi e elementi) e l'icona sceglie la cartella dal tema.
// Se fallisce: rilanciare tool/make_light_icons.dart (vedi l'intestazione).
// Voce senza icona (26/12/2026): icona di riserva fallback.png, chiara nel tema chiaro
// (ThemedPictureIcon), mai uno spazio vuoto.
import 'dart:io';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/spell_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/themed_picture_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _names(String folder) =>
    Directory(folder).listSync().map((f) => f.uri.pathSegments.last).where((n) => n.endsWith('.png')).toSet();

String? _asset(WidgetTester t) {
  final img = t.widget<Image>(find.byType(Image).first).image;
  return img is AssetImage ? img.assetName : null;
}

Widget _app(Widget child, {required bool light}) =>
    MaterialApp(theme: ThemeData(brightness: light ? Brightness.light : Brightness.dark), home: Center(child: child));

void main() {
  test('stessi file nelle cartelle chiare', () {
    expect(_names(spellIconsLightFolder), _names(spellIconsFolder));
    expect(_names(itemIconsLightFolder), _names(itemIconsFolder));
  });

  testWidgets('incantesimo: cartella dal tema', (t) async {
    await t.pumpWidget(_app(const SpellIcon(spellId: 'can001'), light: false));
    expect(_asset(t), 'assets/icons/spells/CAN001.png');
    await t.pumpWidget(_app(const SpellIcon(spellId: 'can001'), light: true));
    await t.pump(const Duration(seconds: 1)); // il cambio di tema è animato
    expect(_asset(t), 'assets/icons/spells_light/CAN001.png');
  });

  testWidgets('elemento: cartella dal tema', (t) async {
    await t.pumpWidget(_app(const ItemIcon(itemId: 'wpn001'), light: false));
    expect(_asset(t), 'assets/models/items/WPN001.png');
    await t.pumpWidget(_app(const ItemIcon(itemId: 'wpn001'), light: true));
    await t.pump(const Duration(seconds: 1)); // il cambio di tema è animato
    expect(_asset(t), 'assets/models/items_light/WPN001.png');
  });

  for (final light in [false, true]) {
    testWidgets('voce senza icona: icona di riserva, tema ${light ? 'chiaro' : 'scuro'}', (t) async {
      expect(File(fallbackIconAsset).existsSync() && File(fallbackIconLightAsset).existsSync(), isTrue);
      await t.pumpWidget(_app(const ItemIcon(itemId: 'zzz999'), light: light));
      // Il file manca: il caricamento fallisce fuori dal tempo finto del test, poi si ridisegna.
      for (var i = 0; i < 4; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump();
      }
      final shown = t.widgetList<Image>(find.byType(Image)).map((i) => (i.image as AssetImage).assetName).toList();
      expect(shown.last, light ? fallbackIconLightAsset : fallbackIconAsset);
      expect(find.byType(SizedBox).evaluate().where((e) => (e.widget as SizedBox).child == null && (e.widget as SizedBox).width == 48), isEmpty);
    });
  }
}
