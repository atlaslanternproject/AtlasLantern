// SITO SENZA CONNESSIONE (23/12/2026) — quali file dell'app si tengono pronti sul
// dispositivo (lib/core/offline/site_offline.dart). Le prove nel browser vero sono in
// test/web_offline/ (service worker, senza rete, versione nuova, spegnimento da remoto).
import 'dart:io';

import 'package:atlaslantern_flutter/core/offline/site_offline.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gli asset dell'app come li elenca Flutter (stessi percorsi della cartella assets/).
List<String> _assets() => [
      for (final f in Directory('assets').listSync(recursive: true).whereType<File>())
        f.path.replaceAll('\\', '/'),
    ];

void main() {
  test('si tengono pronti Biblioteca SRD, icone, oggetti, Lucien e caratteri', () {
    final keys = offlineAssetKeys(_assets());
    for (final must in [
      'assets/compendium/spells_srd.json',
      'assets/compendium/objects_srd.json',
      'assets/compendium/rules_srd.json',
      'assets/compendium/conditions_srd.json',
    ]) {
      expect(keys, contains(must));
    }
    expect(keys.where((k) => k.startsWith('assets/icons/')), isNotEmpty);
    expect(keys.where((k) => k.startsWith('assets/models/items')), isNotEmpty);
    expect(keys.where((k) => k.startsWith('assets/mascot/')), isNotEmpty);
    expect(keys.where((k) => k.startsWith('assets/fonts/')), isNotEmpty);
    expect(offlineFixedUrls, contains('assets/FontManifest.json'));
  });

  // Prima apertura (23/12/2026): i caratteri restano nella copia anche se non si sono mai visti.
  test('caratteri nella copia: Roboto (riserva del motore, non più da Google) e Lexend', () {
    final keys = offlineAssetKeys(_assets());
    expect(keys, contains('assets/fonts/roboto/Roboto-400.ttf'));
    expect(keys, containsAll(['assets/fonts/lexend/Lexend-400.ttf', 'assets/fonts/lexend/Lexend-700.ttf']));
    // Con una famiglia "Roboto" nell'app il motore grafico non va su fonts.gstatic.com.
    expect(File('pubspec.yaml').readAsStringSync(), contains('- family: Roboto'));
  });

  test('non si tengono pronti i modelli dei dadi 3D (solo con l\'accesso, si copiano se usati) né niente di privato', () {
    final keys = offlineAssetKeys([
      ..._assets(),
      'assets/models/dice/d20.glb',
      'packages/model_viewer_plus/assets/model-viewer.min.js',
      'assets/compendium/privato.spells.json', // non esiste: per sicurezza non passerebbe comunque
    ]);
    expect(keys.where((k) => k.startsWith('assets/models/dice/')), isEmpty);
    expect(keys, contains('packages/model_viewer_plus/assets/model-viewer.min.js')); // visore sì (dice_offline_test)
    expect(keys.where((k) => k.toLowerCase().contains('privat')), isEmpty);
    expect(keys, orderedEquals([...keys]..sort()));
  });

  test('spazio: i file dell\'app tenuti pronti pesano meno di 25 MB (più il motore grafico)', () {
    final size = {for (final f in Directory('assets').listSync(recursive: true).whereType<File>()) f.path.replaceAll('\\', '/'): f.lengthSync()};
    final kept = offlineAssetKeys(size.keys).fold<int>(0, (s, k) => s + size[k]!);
    expect(kept, lessThan(25 * 1024 * 1024), reason: '${(kept / 1048576).toStringAsFixed(1)} MB');
  });
}
