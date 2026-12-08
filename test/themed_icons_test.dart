// Icone a due versioni (08/12/2026 sera): le cartelle "_light" hanno gli STESSI file
// delle originali (incantesimi e elementi) e l'icona sceglie la cartella dal tema.
// Se fallisce: rilanciare tool/make_light_icons.dart (vedi l'intestazione).
import 'dart:io';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/spell_icon.dart';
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
}
