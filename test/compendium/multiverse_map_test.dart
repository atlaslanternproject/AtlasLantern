// MAPPA DEL MULTIVERSO e voci dei piani (29/12/2026, Parte 5). Tutto FINTO: nomi, piani e
// immagini inventati (le voci vere e le mappe stanno solo nel pacchetto privato).
// - senza i file privati la mappa non si vede (ospiti, chi non è nella lista);
// - telefono: tre viste a linguette; computer: una mappa sola;
// - toccare un luogo (sulla mappa o nell'elenco) apre la scheda: nome completo, allineamento,
//   città portale, "Apri la voce" se la voce è visibile; aree toccabili ≥ 48;
// - i dati del piano (gruppo, allineamenti, città, tra quali piani) e l'icona CAT005 della voce generale.
import 'dart:convert';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/item_icon.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/private_pictures.dart';
import 'package:atlaslantern_flutter/core/widgets/maps/zone_map.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immagine 1×1 vera (PNG), al posto delle mappe.
final _png = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

Map<String, Object?> _plane(String id, String it, Map<String, Object?> data) => {
      'id': id, 'slug': 'plane.prova_${id.toLowerCase()}', 'type': 'plane', 'source': 'privato', 'status': 'approvata',
      'version': 1, 'name': {'it': it, 'en': it}, 'text': {'it': 'Testo finto.'}, 'data': data,
    };

final _data = CompendiumData([
  CompendiumPack.fromJson({
    'pack': 'planes', 'source': 'privato', 'version': 1,
    'entries': [
      _plane('PNI900', 'Panoramica finta', {'group': 'overview'}),
      _plane('PNI901', 'Piano Alfa', {'group': 'outer', 'alignments': ['Neutrale'], 'gateTown': 'Borgo Beta', 'between': ['PNI902']}),
      _plane('PNI902', 'Piano Gamma', {'group': 'inner'}),
    ],
  }),
]);

Map<String, Object?> _view(List<Map<String, Object?>> zones) => {
      'larghezza': 400, 'altezza': 300, 'zone': zones,
      'scritte': [
        {'chiave': 'alfa', 'x': 100, 'y': 120, 'misura': 14, 'carattere': 'Cinzel', 'peso': 700, 'righe': 1,
          'colore': {'scuro': '#FFFFFF', 'chiaro': '#000000'}, 'alone': {'scuro': '#000000', 'chiaro': '#FFFFFF'}},
      ],
    };

final _mapData = utf8.encode(jsonEncode({
  'views': {
    for (final v in ['computer', 'interni', 'esterni', 'terre'])
      v: _view([
        {'chiave': 'alfa', 'x': 100, 'y': 100, 'raggio': 10, 'codice': 'PNI901'},
        {'chiave': 'c_beta', 'x': 300, 'y': 200, 'raggio': 10},
      ]),
  },
  'texts': {
    'alfa': {'it': 'Alfa', 'en': 'Alpha', 'completo_it': 'Piano Alfa', 'completo_en': 'Plane Alpha', 'codice': 'PNI901',
      'allineamento_it': 'Neutrale', 'allineamento_en': 'Neutral', 'citta': 'c_beta'},
    'c_beta': {'it': 'Borgo Beta', 'en': 'Beta Town', 'conduce_a': 'PNI901'},
  },
}));

void main() {
  Future<void> pump(WidgetTester t, {double width = 412, bool files = true, String id = 'PNI900'}) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = Size(width, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    PrivatePictures.files.value = files
        ? {
            'map_data.json': Uint8List.fromList(_mapData),
            for (final v in ['computer', 'interni', 'esterni', 'terre']) ...{
              'map_${v}_dark.webp': _png,
              'map_${v}_light.webp': _png,
            },
          }
        : const {};
    addTearDown(() => PrivatePictures.files.value = const {});
    final c = ProviderContainer(overrides: [
      compendiumProvider.overrideWith((ref) async => _data),
      preferencesUidProvider.overrideWithValue('u1'),
    ]);
    addTearDown(c.dispose);
    await t.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: _data.byId[id]!, nameOf: entryNamesIn(_data.byId.values, 'it')))),
      ),
    ));
    await t.pumpAndSettle();
  }

  testWidgets('senza file privati: niente mappa', (t) async {
    await pump(t, files: false);
    expect(find.byType(ZoneMap), findsNothing);
    expect(find.text('Testo finto.', findRichText: true), findsOneWidget);
  });

  testWidgets('telefono: tre viste; tocco su un luogo → scheda con allineamento, città e Apri la voce', (t) async {
    final l = await AppLocalizations.delegate.load(const Locale('it'));
    await pump(t);
    for (final v in ['interni', 'esterni', 'terre']) {
      expect(find.byKey(Key('plane-view-$v')), findsOneWidget);
    }
    expect(find.byKey(const Key('plane-map-interni')), findsOneWidget);
    await t.tap(find.byKey(const Key('plane-view-esterni')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('plane-map-esterni')), findsOneWidget);
    // Tocco sulla mappa vicino al simbolo "alfa" (100,100 su 400 di larghezza).
    final box = t.getRect(find.byKey(const Key('plane-map-esterni')));
    final scale = box.width / 400;
    await t.tapAt(box.topLeft + Offset(100 * scale + 3, 100 * scale + 3));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('plane-card-alfa')), findsOneWidget);
    expect(find.text(l.planeAlignment('Neutrale')), findsOneWidget);
    expect(find.text(l.planeGateTown('Borgo Beta')), findsOneWidget);
    expect(find.byKey(const Key('plane-open-PNI901')), findsOneWidget);
    // La città portale dice a quale piano conduce.
    await t.tap(find.byKey(const Key('plane-zone-c_beta')));
    await t.pumpAndSettle();
    expect(find.text(l.planeLeadsTo('Piano Alfa')), findsOneWidget);
    expect(t.getSize(find.byKey(const Key('plane-zone-c_beta'))).height, greaterThanOrEqualTo(48));
  });

  testWidgets('computer: una mappa sola, senza linguette', (t) async {
    await pump(t, width: 1400);
    expect(find.byKey(const Key('plane-map-computer')), findsOneWidget);
    expect(find.byKey(const Key('plane-views')), findsNothing);
  });

  testWidgets('dati del piano e icona della voce generale', (t) async {
    final l = await AppLocalizations.delegate.load(const Locale('it'));
    await pump(t, id: 'PNI901', files: false);
    expect(find.textContaining(l.planeGroup('outer'), findRichText: true), findsOneWidget);
    expect(find.textContaining('Borgo Beta', findRichText: true), findsOneWidget);
    expect(find.textContaining('Piano Gamma', findRichText: true), findsOneWidget);
    await pump(t, files: false);
    expect(t.widget<ItemIcon>(find.byType(ItemIcon).first).itemId, 'CAT005');
  });
}
