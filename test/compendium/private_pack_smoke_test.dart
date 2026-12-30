// PROVA SUL PC CON IL PACCHETTO PRIVATO VERO (29/12/2026, Parte 5). Il pacchetto NON è nel
// repository: la prova gira solo se si indica la sua cartella, altrimenti si salta.
//   ATLAS_PRIVATE_PACKS=<cartella con manifest.json> flutter test test/compendium/private_pack_smoke_test.dart
// Controlla, senza stampare nomi né testi (solo codici e numeri):
// - ogni pacchetto ha l'impronta del manifest, ogni file privato pure;
// - ogni voce mostra la scheda senza errori, in italiano e in inglese, su telefono e computer;
// - le sottoclassi si leggono (dati validi) e la voce generale dei piani mostra la mappa.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_view.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/icons/private_pictures.dart';
import 'package:atlaslantern_flutter/core/widgets/maps/zone_map.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final dir = Platform.environment['ATLAS_PRIVATE_PACKS'];
  final skip = dir == null || !File('$dir/manifest.json').existsSync();
  late Map manifest;
  late CompendiumData data;
  final files = <String, Uint8List>{};

  setUpAll(() {
    if (skip) return;
    manifest = jsonDecode(File('$dir/manifest.json').readAsStringSync()) as Map;
    final packs = <CompendiumPack>[];
    for (final p in (manifest['packs'] as Map).values.cast<Map>()) {
      final bytes = File('$dir/${p['file']}').readAsBytesSync();
      expect(sha256.convert(bytes).toString(), p['sha256'], reason: '${p['file']}');
      packs.add(CompendiumPack.fromJson(jsonDecode(utf8.decode(bytes)) as Map<String, Object?>));
    }
    for (final MapEntry(:key, :value) in ((manifest['files'] as Map?) ?? const {}).entries) {
      final bytes = File('$dir/$key').readAsBytesSync();
      expect(sha256.convert(bytes).toString(), (value as Map)['sha256'], reason: '$key');
      files['$key'] = bytes;
    }
    final public = [
      for (final n in bundledPacks) CompendiumPack.fromJson(jsonDecode(File('assets/compendium/${n}_srd.json').readAsStringSync()) as Map<String, Object?>),
    ];
    data = CompendiumData([...public, ...packs]);
  });

  test('sottoclassi private: dati validi', () {
    final bad = [
      for (final e in data.byId.values)
        if (e.type == 'subclass' && e.source.name == 'privato' && SubclassData.fromData(e.data) == null) e.id,
    ];
    expect(bad, isEmpty);
  }, skip: skip);

  testWidgets('ogni voce privata si apre senza errori (IT/EN, telefono/computer)', (t) async {
    SharedPreferences.setMockInitialValues({});
    PrivatePictures.files.value = Map.unmodifiable(files);
    addTearDown(() => PrivatePictures.files.value = const {});
    final ids = [for (final e in data.byId.values) if (e.source.name == 'privato') e.id];
    var opened = 0;
    for (final (lang, width) in [('it', 412.0), ('en', 1400.0)]) {
      t.view.physicalSize = Size(width, 4000);
      t.view.devicePixelRatio = 1;
      for (final id in ids) {
        final c = ProviderContainer(overrides: [
          compendiumProvider.overrideWith((ref) async => data),
          preferencesUidProvider.overrideWithValue('u1'),
        ]);
        await t.pumpWidget(UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: buildAppTheme(light: lang == 'en'),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SingleChildScrollView(child: EntryView(entry: data.byId[id]!, nameOf: entryNamesIn(data.byId.values, lang)))),
          ),
        ));
        await t.pump();
        await t.pump();
        expect(t.takeException(), isNull, reason: '$id $lang');
        if (data.byId[id]!.type == 'plane' && data.byId[id]!.data['group'] == 'overview') {
          expect(find.byType(ZoneMap), findsOneWidget, reason: 'mappa in $id');
        }
        c.dispose();
        opened++;
      }
    }
    t.view.reset();
    // ignore: avoid_print
    print('voci private aperte: $opened, file privati: ${files.length}');
  }, skip: skip);
}
